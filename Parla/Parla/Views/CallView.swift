import SwiftUI

struct CallHomeView: View {
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var conversation: ConversationController
    var onNeedKey: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if conversation.phase == .report, conversation.report != nil, conversation.mode == .call {
                CallReportView()
            } else if conversation.isInCall || (conversation.mode == .call && conversation.phase == .connecting) {
                ActiveCallView()
            } else {
                preCall
            }
        }
        // End is the way out of a live call. Leaving another way would keep the mic open off screen.
        .navigationBarBackButtonHidden(conversation.isInCall)
        .interactiveDismissDisabled(conversation.isInCall)
        .onDisappear { Task { await conversation.leaveScreen() } }
    }

    private var preCall: some View {
        ZStack {
            SF.bg.ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()
                TutorMark(
                    name: settings.character.name,
                    size: 120,
                    assetName: settings.character.assetName(for: settings.relationshipStage),
                    stage: settings.relationshipStage
                )
                Text(settings.character.name)
                    .font(SF.display(30))
                    .foregroundStyle(SF.ink)
                Text(settings.character.vibe)
                    .font(SF.ui(16))
                    .foregroundStyle(SF.muted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)

                Text("\(settings.language.displayName) · \(settings.talkLevel.title) · \(settings.topic.title)")
                    .font(SF.caption(14))
                    .foregroundStyle(SF.muted)
                Text(settings.talkLevel.blurb)
                    .font(SF.ui(13))
                    .foregroundStyle(SF.faint)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)

                if let err = conversation.error {
                    Text(err).font(SF.ui(14)).foregroundStyle(SF.danger).padding(.horizontal)
                }

                Spacer()

                if settings.hasAPIKey {
                    Button("Start talk") {
                        Task { await conversation.startCall() }
                    }
                    .buttonStyle(PrimaryButton())
                    .padding(.horizontal, 28)
                    Text("No button after this. A short pause stays with you. Notes wait until the end.")
                        .font(SF.ui(13))
                        .foregroundStyle(SF.muted)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                } else {
                    VStack(spacing: 12) {
                        Text("Talk is part of Free talk")
                            .font(SF.uiBold(17))
                            .foregroundStyle(SF.ink)
                        Text("Lessons work without it. Set up Free talk in Settings, from the menu, to talk freely.")
                            .font(SF.ui(15))
                            .foregroundStyle(SF.muted)
                            .multilineTextAlignment(.center)
                        Button("Back to the menu") { onNeedKey(); dismiss() }
                            .buttonStyle(PrimaryButton(filled: false))
                    }
                    .padding(.horizontal, 24)
                }
                Spacer().frame(height: 24)
            }
        }
    }

}

struct ActiveCallView: View {
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var conversation: ConversationController
    @State private var showCoach = false

    /// Deep talk counts toward a minimum before a rating can pass, so show progress toward it.
    private var turnLabel: String {
        guard conversation.deepTopic != nil else { return "\(conversation.turnCount) turns" }
        let own = DeepTalk.learnerTurns(conversation.messages)
        return own >= DeepTalk.minLearnerTurns
            ? "\(own) turns, enough to rate"
            : "\(own) of \(DeepTalk.minLearnerTurns) turns"
    }

    var body: some View {
        ZStack {
            SF.bg.ignoresSafeArea()

            VStack(spacing: 20) {
                HStack {
                    StageChip(
                        text: statusLabel,
                        tone: conversation.phase == .listening ? .turn : .accent
                    )
                    Spacer()
                    Text(turnLabel)
                        .font(SF.caption(13))
                        .foregroundStyle(SF.muted)
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)

                Spacer()

                Button {
                    conversation.interruptTutor()
                } label: {
                    TutorMark(
                        name: settings.character.name,
                        active: conversation.phase == .tutorSpeaking || conversation.phase == .listening,
                        size: 140,
                        assetName: settings.character.assetName(for: settings.relationshipStage),
                        stage: settings.relationshipStage
                    )
                }
                .buttonStyle(.plain)
                .disabled(conversation.phase != .tutorSpeaking)
                .accessibilityLabel(conversation.phase == .tutorSpeaking ? "Tap to jump in" : settings.character.name)

                Text(settings.character.name)
                    .font(SF.display(26))
                    .foregroundStyle(SF.ink)

                if conversation.phase == .tutorSpeaking {
                    Text("Tap them to jump in")
                        .font(SF.ui(13))
                        .foregroundStyle(SF.muted)
                        .transition(.opacity)
                }

                if let last = conversation.messages.last(where: { $0.role == .tutor }) {
                    Text(last.text)
                        .font(SF.uiBold(20))
                        .foregroundStyle(SF.ink)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 28)
                        .transition(.opacity)
                }

                if conversation.phase == .listening {
                    VStack(spacing: 8) {
                        Text(conversation.liveTranscript.isEmpty ? "Listening… just talk" : conversation.liveTranscript)
                            .font(SF.ui(17))
                            .foregroundStyle(SF.accent)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                            .animation(.easeInOut, value: conversation.liveTranscript)
                        Text("A short pause stays open")
                            .font(SF.caption(12))
                            .foregroundStyle(SF.muted)
                    }
                } else if conversation.phase == .thinking || conversation.phase == .connecting {
                    ProgressView().tint(SF.accent)
                }

                Spacer()

                HStack(spacing: 36) {
                    Button {
                        Task { await conversation.skipTrySomething() }
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: "forward.fill")
                                .font(.title2)
                                .frame(width: 64, height: 64)
                                .background(SF.surface)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(SF.line, lineWidth: 1))
                            Text("Blanked").font(SF.caption(12))
                        }
                        .foregroundStyle(SF.ink)
                    }

                    Button {
                        Task { await conversation.hangUp() }
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: "phone.down.fill")
                                .font(.title)
                                .frame(width: 76, height: 76)
                                .background(SF.danger)
                                .clipShape(Circle())
                            Text("End").font(SF.caption(12))
                        }
                        .foregroundStyle(.white)
                    }
                }
                .padding(.bottom, 36)
            }

            if showCoach {
                callCoach
            }
        }
        .animation(.easeOut(duration: 0.25), value: conversation.latestCorrections)
        .animation(.easeOut(duration: 0.2), value: conversation.phase)
        .onAppear {
            if !settings.hasSeenCallCoach {
                showCoach = true
            }
        }
        .onChange(of: conversation.phase) { _, phase in
            // Auto-dismiss coach once they reach their first listening turn.
            if phase == .listening, showCoach {
                dismissCoach()
            }
        }
    }

    private var callCoach: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
                .onTapGesture { dismissCoach() }

            VStack(spacing: 14) {
                StageChip(text: "Quick tip", tone: .accent)
                Text("Talk naturally. A short pause stays open, and it sends when the sentence is done.\n\nFrozen? Hit Blanked. Jump in anytime by tapping \(settings.character.name).")
                    .font(SF.ui(16))
                    .foregroundStyle(SF.ink)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                Text("Tap anywhere to continue")
                    .font(SF.caption(13))
                    .foregroundStyle(SF.muted)
            }
            .padding(24)
            .frame(maxWidth: .infinity)
            .background(SF.surface)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(SF.line, lineWidth: 1)
            )
            .padding(.horizontal, 28)
        }
        .transition(.opacity)
    }

    private func dismissCoach() {
        withAnimation(.easeOut(duration: 0.2)) { showCoach = false }
        settings.hasSeenCallCoach = true
    }

    private var statusLabel: String {
        switch conversation.phase {
        case .connecting: return "Connecting…"
        case .tutorSpeaking: return "\(settings.character.name) is talking"
        case .listening: return "Your turn. Speak"
        case .thinking: return "Thinking…"
        default: return "On call"
        }
    }
}

struct CallReportView: View {
    @EnvironmentObject private var conversation: ConversationController

    var body: some View {
        Group {
            ScrollView {
                if let r = conversation.report {
                    VStack(alignment: .leading, spacing: 18) {
                        StageChip(text: "Recap", tone: .success)
                        Text(r.scoreLabel)
                            .font(SF.display(32))
                            .foregroundStyle(SF.success)
                        Text(r.summary)
                            .font(SF.ui(16))
                            .foregroundStyle(SF.muted)
                            .lineSpacing(2)

                        section("What worked", r.strengths, SF.success)
                        section("Practice next", r.focusNext, SF.turn)
                        section("Steal these phrases", r.keyPhrases.map { item in
                            if let meaning = item.meaning, !meaning.isEmpty {
                                return "\(item.phrase): \(meaning)"
                            }
                            return item.phrase
                        }, SF.accent)
                    }
                    .padding(20)
                }
            }
            .background(SF.bg.ignoresSafeArea())
            .navigationTitle("Recap")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { conversation.dismissReport() }
                        .font(SF.uiBold(16))
                }
            }
        }
    }

    private func section(_ title: String, _ items: [String], _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(SF.uiBold(16)).foregroundStyle(color)
            ForEach(items, id: \.self) { item in
                Text(item)
                    .font(SF.ui(16))
                    .foregroundStyle(SF.ink)
                    .padding(.leading, 2)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SF.surface)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(SF.line, lineWidth: 1)
        )
    }
}
