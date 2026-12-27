import SwiftUI

/// Pick one of the illustrated looks. Shown once after Welcome and again from Me.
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
            SceneBackdrop(sceneKey: "scene_plaza")
                .ignoresSafeArea()
            LinearGradient(colors: [.black.opacity(0.55), .clear], startPoint: .top, endPoint: .center)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                header
                preview
                picker
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            if onboarding {
                Button {
                    settings.editingDetails = true
                } label: {
                    Label("Back", systemImage: "chevron.left")
                        .font(Parla.uiBold(15))
                        .foregroundStyle(.white)
                }
                .buttonStyle(QuietButton(alignment: .leading))
            }
            Text(onboarding ? "Pick your look" : "Your look")
                .font(Parla.display(28))
                .foregroundStyle(.white)
            Text("This is you in every scene. Tap to see them react.")
                .font(Parla.ui(13))
                .foregroundStyle(.white.opacity(0.75))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 58)
        .padding(.bottom, 4)
    }

    private var preview: some View {
        let current = showcase[showcaseIndex % showcase.count]
        return CharacterView(
            spec: settings.playerLook,
            pose: current.0,
            expression: current.1,
            alive: true
        )
        .padding(.top, 12)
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

    private func lookSpec(_ look: ArtLook) -> CharacterSpec {
        var spec = settings.playerLook
        spec.art = look.prefix
        return spec
    }
}
