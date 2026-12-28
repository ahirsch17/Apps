import SwiftUI

/// Pick who you are and one of the illustrated looks. Shown once during setup and again from Me.
struct LookPickerView: View {
    @EnvironmentObject private var settings: SettingsStore
    @Environment(\.dismiss) private var dismiss
    var onboarding = false

    @State private var showcaseIndex = 0

    private let showcase: [(Pose, Expression)] = [
        (.stand, .happy), (.cheer, .laugh), (.stand, .thinking), (.stand, .neutral)
    ]

    private var selected: ArtLook {
        ArtLook(prefix: settings.playerLook.art) ?? .a
    }

    var body: some View {
        ZStack {
            GeometryReader { geo in
                Image(Locations.resolve("scene_plaza"))
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)
            VStack(spacing: 0) {
                preview
                picker
            }
        }
        .overlay(alignment: .topLeading) {
            if onboarding {
                Button { settings.editingDetails = true } label: {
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
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(onboarding ? "Pick your look" : "Your look")
                .font(Parla.display(28))
                .foregroundStyle(Parla.ink)
            Text("This is you in every scene. Tap your character to see them react.")
                .font(Parla.ui(15))
                .foregroundStyle(Parla.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var preview: some View {
        let current = showcase[showcaseIndex % showcase.count]
        return CharacterView(
            spec: settings.playerLook,
            pose: current.0,
            expression: current.1,
            alive: true
        )
        .padding(.top, 56)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .onTapGesture { showcaseIndex += 1 }
    }

    /// Picking a look must not change the grammar gender, so only this gender's looks are offered.
    private var looks: [ArtLook] {
        ArtLook.allCases.filter { $0.gender == settings.playerAvatar.gender }
    }

    private var picker: some View {
        VStack(spacing: 16) {
            header
            genderToggle
            HStack(spacing: 12) {
                ForEach(Array(looks.enumerated()), id: \.element) { number, look in
                    let on = look == selected
                    Button {
                        withAnimation(.easeOut(duration: 0.2)) {
                            settings.chooseLook(look)
                            showcaseIndex = 0
                        }
                    } label: {
                        CharacterBust(spec: lookSpec(look), expression: .happy)
                            .frame(width: 66, height: 66)
                            .background(Parla.accentSoft)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(on ? Parla.accent : Parla.line, lineWidth: on ? 3 : 1))
                            .scaleEffect(on ? 1.06 : 1)
                            // The bust is drawn larger and clipped. Without this its hidden part steals taps from the button below.
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Look \(number + 1) of \(looks.count)")
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }

            Button(onboarding ? "This is me" : "Done") {
                settings.hasBuiltLook = true
                if !onboarding { dismiss() }
            }
            .buttonStyle(PrimaryButton())
        }
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .padding(.bottom, 22)
        .background(
            Parla.canvas
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 30, topTrailingRadius: 30, style: .continuous))
                .ignoresSafeArea(edges: .bottom)
        )
    }

    /// Many languages change words with the speaker, so this also sets how your own lines are written.
    private var genderToggle: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                ForEach(PlayerGender.allCases) { option in
                    let on = settings.playerAvatar.gender == option
                    Button {
                        withAnimation(.easeOut(duration: 0.15)) {
                            settings.setGender(option)
                            showcaseIndex = 0
                        }
                    } label: {
                        Text(option.label)
                            .font(Parla.uiBold(15))
                            .foregroundStyle(on ? .white : Parla.ink)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(on ? Parla.accent : Parla.surface, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            Text("Some languages change words with the speaker. Your lines will match this.")
                .font(Parla.ui(13))
                .foregroundStyle(Parla.muted)
        }
    }

    private func lookSpec(_ look: ArtLook) -> CharacterSpec {
        var spec = settings.playerLook
        spec.art = look.prefix
        return spec
    }
}
