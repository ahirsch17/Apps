import SwiftUI

/// Asks who you are before the lessons: name, age, and hometown. The lessons say these out loud,
/// so they're filled into the lines ("Me llamo Jack", "Tengo veintitrés años", "Soy de Chicago").
struct PlayerDetailsView: View {
    @EnvironmentObject private var settings: SettingsStore
    @State private var name = ""
    @State private var age = ""
    @State private var hometown = ""
    @FocusState private var focus: Field?

    private enum Field { case name, age, town }

    private var cleanName: String {
        String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(20))
    }
    private var cleanTown: String {
        String(hometown.trimmingCharacters(in: .whitespacesAndNewlines).prefix(30))
    }
    private var ageValue: Int? {
        guard let n = Int(age.trimmingCharacters(in: .whitespaces)), (LegalInfo.minimumAge...99).contains(n) else { return nil }
        return n
    }
    /// Someone younger than the minimum is stopped here. Nothing they type is saved.
    private var tooYoung: Bool {
        guard focus != .age, let n = Int(age.trimmingCharacters(in: .whitespaces)) else { return false }
        return n >= 1 && n < LegalInfo.minimumAge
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
                        settings.hasSeenBackstory = false
                    } label: {
                        Label("Back", systemImage: "chevron.left")
                            .font(Parla.uiBold(15))
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(QuietButton(alignment: .leading))
                    Text("Before the lessons")
                        .font(Parla.caption(13))
                        .foregroundStyle(.white.opacity(0.75))
                    Text("Tell us about you")
                        .font(Parla.display(30))
                        .foregroundStyle(.white)
                    Text("Your first lines are about you.")
                        .font(Parla.ui(15))
                        .foregroundStyle(.white.opacity(0.85))
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Stays on this iPhone. Age only checks you're \(LegalInfo.minimumAge)+.")
                        .font(Parla.ui(13))
                        .foregroundStyle(.white.opacity(0.8))
                        .fixedSize(horizontal: false, vertical: true)

                    field("Your first name", text: $name, focus: .name, capitalize: true)
                        .textContentType(.givenName)
                    field("Your age", text: $age, focus: .age, keyboard: .numberPad)
                    if tooYoung {
                        Text("Parla is for ages \(LegalInfo.minimumAge) and up, so we can't go further. Nothing you've entered has been saved.")
                            .font(Parla.uiBold(14))
                            .foregroundStyle(.white)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    field("Where you're from, e.g. Chicago", text: $hometown, focus: .town, capitalize: true)

                    Text(preview)
                        .font(Parla.ui(14))
                        .foregroundStyle(.white.opacity(0.8))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 4)

                    Button("Continue", action: save)
                        .buttonStyle(PrimaryButton(filled: canContinue))
                        .disabled(!canContinue)
                        .padding(.top, 6)
                }
                .padding(24)
                .photoCard(cornerRadius: 14)
                .padding(.horizontal, 20)
                .padding(.vertical, 40)
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                if focus == .age { Button("Next") { advance(from: .age) } }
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
        TextField("", text: text, prompt: Text(title).foregroundStyle(.white.opacity(0.5)))
            .font(Parla.uiBold(20))
            .foregroundStyle(.white)
            .keyboardType(keyboard)
            .textInputAutocapitalization(capitalize ? .words : .never)
            .autocorrectionDisabled()
            .submitLabel(field == .town ? .done : .next)
            .focused($focus, equals: field)
            .onSubmit { advance(from: field) }
            .padding(14)
            .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.white.opacity(0.3), lineWidth: 1))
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
        settings.playerName = cleanName
        settings.playerAge = years
        settings.playerHometown = cleanTown
        settings.editingDetails = false
    }
}
