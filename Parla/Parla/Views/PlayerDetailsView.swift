import SwiftUI

/// Parla is for learners aged 13 and up. Nothing typed on the details screen is saved below that age.
enum AgeGate {
    static let maximumAge = 99

    static func allows(_ age: Int) -> Bool {
        (LegalInfo.minimumAge...maximumAge).contains(age)
    }

    static func parse(_ text: String) -> Int? {
        guard let n = Int(text.trimmingCharacters(in: .whitespaces)), allows(n) else { return nil }
        return n
    }

    static func isTooYoung(_ text: String) -> Bool {
        guard let n = Int(text.trimmingCharacters(in: .whitespaces)) else { return false }
        return n >= 1 && n < LegalInfo.minimumAge
    }
}

/// Asks who you are before the lessons: name, age, and hometown. The lessons say these out loud,
/// so they're filled into the lines ("Me llamo Jack", "Tengo veintitrés años", "Soy de Chicago").
struct PlayerDetailsView: View {
    @EnvironmentObject private var settings: SettingsStore
    @State private var name = ""
    @State private var age = ""
    @State private var hometown = ""
    @FocusState private var focus: Field?
    @State private var showTerms = false

    private enum Field { case name, age, town }

    private var cleanName: String {
        String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(20))
    }
    private var cleanTown: String {
        String(hometown.trimmingCharacters(in: .whitespacesAndNewlines).prefix(30))
    }
    private var ageValue: Int? {
        AgeGate.parse(age)
    }
    /// Someone younger than the minimum is stopped here. Nothing they type is saved.
    private var tooYoung: Bool {
        let digits = age.trimmingCharacters(in: .whitespaces)
        // While typing, wait for two digits or a first digit that can't grow into an allowed age.
        let settled = focus != .age || digits.count >= 2 || (digits.count == 1 && digits != "1")
        return settled && AgeGate.isTooYoung(digits)
    }
    private var canContinue: Bool {
        !cleanName.isEmpty && ageValue != nil && !cleanTown.isEmpty
    }

    var body: some View {
        ZStack {
            SceneBackdrop(sceneKey: "scene_cafe")
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Button {
                        focus = nil
                        settings.hasSeenWelcome = false
                    } label: {
                        Label("Back", systemImage: "chevron.left")
                            .font(Parla.uiBold(15))
                            .foregroundStyle(Parla.ink)
                    }
                    .buttonStyle(QuietButton(alignment: .leading))
                    Text("\(settings.character.name) wants to know you")
                        .font(Parla.display(30))
                        .foregroundStyle(Parla.ink)
                    Text("Your first conversation is about you, so your lines use this.")
                        .font(Parla.ui(15))
                        .foregroundStyle(Parla.muted)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Saved on this iPhone. You can use a nickname. Parla is for ages \(LegalInfo.minimumAge) and up.")
                        .font(Parla.ui(13))
                        .foregroundStyle(Parla.muted)
                        .fixedSize(horizontal: false, vertical: true)

                    field("Your first name", text: $name, focus: .name, capitalize: true)
                        .textContentType(.givenName)
                    field("Your age", text: $age, focus: .age, keyboard: .numberPad)
                    if tooYoung {
                        Text("Parla is for ages \(LegalInfo.minimumAge) and up, so we can't go further. Nothing you've entered has been saved.")
                            .font(Parla.uiBold(14))
                            .foregroundStyle(Parla.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let n = Int(age), n > AgeGate.maximumAge {
                        Text("Enter an age up to \(AgeGate.maximumAge).")
                            .font(Parla.uiBold(14))
                            .foregroundStyle(Parla.ink)
                    }
                    field("Where you're from", text: $hometown, focus: .town, capitalize: true)

                    if focus == .age {
                        Button("Next") { advance(from: .age) }
                            .font(Parla.uiBold(15))
                            .foregroundStyle(Parla.accent)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }

                    Text(preview)
                        .font(Parla.ui(14))
                        .foregroundStyle(Parla.muted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 4)

                    Button("Continue", action: save)
                        .buttonStyle(PrimaryButton())
                        .disabled(!canContinue)
                        .padding(.top, 6)

                    HStack(spacing: 16) {
                        Link("Privacy policy", destination: URL(string: LegalInfo.privacyURL)!)
                        Button("Terms of use") { focus = nil; showTerms = true }
                    }
                    .font(Parla.ui(13))
                    .foregroundStyle(Parla.muted)
                    .frame(maxWidth: .infinity)
                }
                .padding(24)
                .background(Parla.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .padding(.horizontal, 20)
                .padding(.vertical, 40)
            }
        }
        .sheet(isPresented: $showTerms) {
            NavigationStack {
                LegalPageView(page: .terms)
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showTerms = false } } }
            }
        }
        .onAppear {
            name = settings.playerName
            age = settings.playerAge > 0 ? String(settings.playerAge) : ""
            hometown = settings.playerHometown
            focus = .name
        }
    }

    /// Shows the first line the way it'll be said, so the blanks make sense.
    private var preview: String {
        let lines = SpeakPath.aboutYouLines(
            for: settings.language,
            name: cleanName.isEmpty ? "Jack" : cleanName,
            age: ageValue ?? 20,
            hometown: cleanTown.isEmpty ? "Chicago" : cleanTown
        )
        return "You'll practice: " + lines.map { "“\(SpeechGrade.forSpeaker($0, language: settings.language))”" }.joined(separator: "  ")
    }

    private func field(_ title: String, text: Binding<String>, focus field: Field, keyboard: UIKeyboardType = .default, capitalize: Bool = false) -> some View {
        TextField("", text: text, prompt: Text(title).foregroundStyle(Parla.faint))
            .font(Parla.uiBold(20))
            .foregroundStyle(Parla.ink)
            .keyboardType(keyboard)
            .textInputAutocapitalization(capitalize ? .words : .never)
            .autocorrectionDisabled()
            .submitLabel(field == .town ? .done : .next)
            .focused($focus, equals: field)
            .accessibilityLabel(title)
            .onSubmit { advance(from: field) }
            .padding(14)
            .background(Parla.canvas, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Parla.line, lineWidth: 1))
    }

    private func advance(from field: Field) {
        switch field {
        case .name: focus = .age
        case .age: focus = .town
        case .town:
            focus = nil
            if canContinue { save() }
        }
    }

    private func save() {
        guard canContinue, let years = ageValue else { return }
        focus = nil
        settings.savePlayerDetails(name: cleanName, age: years, hometown: cleanTown)
    }
}
