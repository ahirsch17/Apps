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

/// Who you are: name, age, hometown and the character who plays you. The lessons say these out loud
/// ("Me llamo Maya", "Tengo veintitrés años", "Soy de Denver").
struct PlayerDetailsView: View {
    @EnvironmentObject private var settings: SettingsStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var header: OnboardingHeader? = OnboardingHeader(step: 1, total: 4)
    var onDone: () -> Void = {}

    @State private var name = ""
    @State private var age = ""
    @State private var hometown = ""
    @State private var look: ArtLook = .b
    @FocusState private var focus: Field?
    @State private var legal: LegalPage?
    /// Setup asks about you first, then about the character on a page of its own.
    @State private var choosingLook = false

    private enum Field { case name, age, town }

    private var cleanName: String {
        String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(20))
    }
    private var cleanTown: String {
        String(hometown.trimmingCharacters(in: .whitespacesAndNewlines).prefix(30))
    }
    private var ageValue: Int? { AgeGate.parse(age) }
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
            if choosingLook {
                characterPage.transition(.opacity)
            } else {
                detailsPage.transition(.opacity)
            }
        }
        .sheet(item: $legal) { page in
            NavigationStack {
                LegalPageView(page: page)
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { legal = nil } } }
            }
        }
        .onAppear {
            name = settings.playerName
            age = settings.playerAge > 0 ? String(settings.playerAge) : ""
            hometown = settings.playerHometown
            look = ArtLook(prefix: settings.playerLook.art)
                ?? ArtLook.closest(to: settings.playerLook, gender: settings.playerAvatar.gender)
            #if DEBUG
            if ProcessInfo.processInfo.environment["PARLA_STEP"] == "character" { choosingLook = true }
            #endif
        }
    }

    private var detailsPage: some View {
        OnboardingPage(
            header: header,
            title: header == nil ? "Your details" : "Hi, what's your name?",
            subtitle: "A nickname is fine. This stays on your iPhone."
        ) {
            VStack(alignment: .leading, spacing: 26) {
                field("Your first name", prompt: "Name or nickname", text: $name, focus: .name, capitalize: true)
                field("Your age", prompt: "How old are you?", text: $age, focus: .age, keyboard: .numberPad)
                field("Where you're from", prompt: "City or country", text: $hometown, focus: .town, capitalize: true)
                if tooYoung {
                    notice("Parla is for ages \(LegalInfo.minimumAge) and up, so we can't go further. Nothing you've entered has been saved.")
                } else if let n = Int(age), n > AgeGate.maximumAge {
                    notice("Enter an age up to \(AgeGate.maximumAge).")
                }
            }
            if header == nil {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Your character")
                        .font(Parla.caption(13))
                        .foregroundStyle(Parla.muted)
                    lookRow
                    phrasing
                }
            }
        } footer: {
            if header == nil {
                Button("Save", action: save)
                    .buttonStyle(PrimaryButton())
                    .disabled(!canContinue)
            } else {
                Button("Continue") {
                    guard canContinue else { return }
                    focus = nil
                    turn(toLook: true)
                }
                .buttonStyle(PrimaryButton())
                .disabled(!canContinue)
                if focus == nil {
                    HStack(spacing: 20) {
                        Button("Privacy policy") { legal = .privacy }
                        Button("Terms of use") { legal = .terms }
                    }
                    .font(Parla.ui(13))
                    .foregroundStyle(Parla.muted)
                    .buttonStyle(QuietButton())
                }
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(focus == .town ? "Done" : "Next field") { advance(from: focus ?? .name) }
                    .font(Parla.uiBold(16))
            }
        }
    }

    private var characterPage: some View {
        OnboardingPage(
            header: header.map { OnboardingHeader(step: $0.step + 1, total: $0.total, onBack: { turn(toLook: false) }) },
            title: "Choose your character",
            subtitle: "This is you in every scene."
        ) {
            VStack(spacing: 22) {
                CharacterView(spec: lookSpec(look), pose: .stand, expression: .happy, alive: true)
                    .frame(height: 280)
                    .frame(maxWidth: .infinity)
                    .background(alignment: .bottom) {
                        Circle().fill(Parla.accentSoft).frame(width: 230, height: 230)
                    }
                    .id(look)
                    .accessibilityHidden(true)
                lookRow
                phrasing
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        } footer: {
            Button("Continue", action: save)
                .buttonStyle(PrimaryButton())
                .disabled(!canContinue)
        }
    }

    private func turn(toLook: Bool) {
        withAnimation(.easeOut(duration: reduceMotion ? 0.1 : 0.22)) { choosingLook = toLook }
    }

    private var lookRow: some View {
        HStack(spacing: 0) {
            ForEach(ArtLook.allCases) { option in
                let on = option == look
                Button { look = option } label: {
                    CharacterBust(spec: lookSpec(option), expression: .happy)
                        .accessibilityHidden(true)
                        .frame(width: 62, height: 62)
                        .background(on ? Parla.accentSoft : Parla.wash)
                        .clipShape(Circle())
                        .padding(4)
                        .overlay(Circle().strokeBorder(on ? Parla.accent : .clear, lineWidth: 2))
                        .opacity(on ? 1 : 0.75)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
                .accessibilityLabel("\(option.gender.label) character \(ArtLook.allCases.filter { $0.gender == option.gender }.firstIndex(of: option)! + 1)")
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }

    private var phrasing: some View {
        Text("\(look.gender.label) phrasing in your lessons")
            .font(Parla.ui(14))
            .foregroundStyle(Parla.muted)
    }

    private func lookSpec(_ option: ArtLook) -> CharacterSpec {
        var spec = settings.playerLook
        spec.art = option.prefix
        return spec
    }

    private func notice(_ text: String) -> some View {
        Text(text)
            .font(Parla.caption(15))
            .foregroundStyle(Parla.danger)
            .fixedSize(horizontal: false, vertical: true)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Parla.dangerSoft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func field(_ title: String, prompt: String, text: Binding<String>, focus field: Field, keyboard: UIKeyboardType = .default, capitalize: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(Parla.caption(13))
                .foregroundStyle(focus == field ? Parla.accent : Parla.muted)
                .accessibilityHidden(true)
            TextField("", text: text, prompt: Text(prompt).foregroundStyle(Parla.faint.opacity(0.75)))
                .font(Parla.caption(19))
                .foregroundStyle(Parla.ink)
                .keyboardType(keyboard)
                .textContentType(field == .name ? .givenName : field == .town ? .addressCity : nil)
                .textInputAutocapitalization(capitalize ? .words : .never)
                .autocorrectionDisabled()
                .submitLabel(field == .town ? .done : .next)
                .focused($focus, equals: field)
                .accessibilityLabel(title)
                .accessibilityIdentifier(title)
                .onSubmit { advance(from: field) }
                .padding(.vertical, 8)
                .frame(minHeight: 40)
            Rectangle()
                .fill(focus == field ? Parla.accent : Parla.line)
                .frame(height: focus == field ? 2 : 1)
        }
        .contentShape(Rectangle())
        .onTapGesture { focus = field }
    }

    private func advance(from field: Field) {
        switch field {
        case .name: focus = .age
        case .age: focus = .town
        case .town: focus = nil
        }
    }

    private func save() {
        guard canContinue, let years = ageValue,
              settings.savePlayerDetails(name: cleanName, age: years, hometown: cleanTown) else { return }
        focus = nil
        if settings.playerAvatar.gender != look.gender { settings.setGender(look.gender) }
        if settings.playerLook.art != look.prefix { settings.chooseLook(look) }
        settings.hasBuiltLook = true
        onDone()
    }
}
