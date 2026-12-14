import SwiftUI

struct TextHomeView: View {
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var conversation: ConversationController
    @State private var draft = ""
    var onNeedKey: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            Group {
                if !settings.hasAPIKey {
                    locked
                } else if conversation.isCallBlockingText {
                    callBusy
                } else if conversation.phase == .report, conversation.mode == .text {
                    CallReportView()
                } else {
                    chat
                }
            }
            .navigationTitle(settings.character.name)
            .toolbar {
                if settings.hasAPIKey && !conversation.isCallBlockingText {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button("New chat") { Task { await conversation.startText() } }
                            Button("End & recap", role: .destructive) { Task { await conversation.hangUp() } }
                        } label: { Image(systemName: "ellipsis.circle") }
                    }
                }
            }
            .task {
                if settings.hasAPIKey {
                    await conversation.startTextIfNeeded()
                }
            }
            .onDisappear { Task { await conversation.leaveScreen() } }
        }
    }

    private var locked: some View {
        VStack(spacing: 16) {
            TutorMark(name: settings.character.name, size: 88)
            Text("Chat with \(settings.character.name)")
                .font(SF.display(26))
                .foregroundStyle(SF.ink)
            Text("One line at a time. Turn on Free talk in Settings to use this.")
                .font(SF.ui(15))
                .foregroundStyle(SF.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button("Back to the menu") { onNeedKey(); dismiss() }
                .buttonStyle(PrimaryButton())
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(SF.bg)
    }

    private var callBusy: some View {
        VStack(spacing: 16) {
            Image(systemName: "phone.fill")
                .font(.system(size: 36))
                .foregroundStyle(SF.accent)
            Text("You're on a talk")
                .font(SF.display(26))
                .foregroundStyle(SF.ink)
            Text("Hang up when you're done. Chat keeps its own thread so nothing gets mixed up.")
                .font(SF.ui(15))
                .foregroundStyle(SF.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(SF.bg)
    }

    private var chat: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(conversation.messages) { msg in
                            bubble(msg).id(msg.id)
                        }
                        if conversation.phase == .thinking {
                            ProgressView().tint(SF.accent).padding().id("load")
                        }
                    }
                    .padding()
                }
                .onChange(of: conversation.messages.count) { _, _ in
                    if let last = conversation.messages.last {
                        withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                    }
                }
            }

            if let err = conversation.error {
                Text(err).font(SF.ui(13)).foregroundStyle(SF.danger).padding(.horizontal)
            }

            if conversation.phase == .listening {
                Text(conversation.liveTranscript.isEmpty ? "Listening…" : conversation.liveTranscript)
                    .font(SF.ui(16))
                    .foregroundStyle(SF.accent)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                Text("A short pause stays open.")
                    .font(SF.caption(13))
                    .foregroundStyle(SF.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
            }

            Button(conversation.phase == .listening ? "Done speaking" : "Speak") {
                if conversation.phase == .listening {
                    conversation.commitChatTurn()
                } else {
                    Task { await conversation.listenForChatTurn() }
                }
            }
            .buttonStyle(PrimaryButton(filled: conversation.phase == .listening, tint: conversation.phase == .listening ? SF.turn : SF.accent))
            .disabled(conversation.phase == .thinking || conversation.phase == .connecting || conversation.phase == .tutorSpeaking)
            .padding(.horizontal, 16)
            .padding(.top, 8)

            if conversation.phase != .listening {
                Text("Read the note, then speak. A one-second pause will not send.")
                    .font(SF.caption(13))
                    .foregroundStyle(SF.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.top, 6)
            }

            HStack(spacing: 10) {
                Button {
                    Task { await conversation.skipTrySomething() }
                } label: {
                    Image(systemName: "forward.fill")
                        .foregroundStyle(SF.ink)
                        .frame(width: 44, height: 44)
                        .background(SF.surface)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(SF.line, lineWidth: 1))
                }
                .accessibilityLabel("I blanked")

                TextField("Message in \(settings.language.displayName)…", text: $draft, axis: .vertical)
                    .lineLimit(1...4)
                    .padding(12)
                    .background(SF.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(SF.line, lineWidth: 1)
                    )

                Button {
                    let t = draft
                    draft = ""
                    Task { await conversation.sendText(t) }
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(SF.accent)
                }
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || conversation.phase == .thinking)
            }
            .padding(12)
            .background(SF.bg)
        }
        .background(SF.bg)
    }

    private func bubble(_ msg: ChatMessage) -> some View {
        VStack(alignment: msg.role == .user ? .trailing : .leading, spacing: 6) {
            if msg.role == .tutor {
                Text(settings.character.name)
                    .font(SF.caption(12))
                    .foregroundStyle(SF.muted)
            }
            Text(msg.text)
                .font(SF.ui(17))
                .padding(12)
                .background(msg.role == .user ? SF.accent : SF.surface)
                .foregroundStyle(msg.role == .user ? Color.white : SF.ink)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(msg.role == .user ? Color.clear : SF.line, lineWidth: 1)
                )
                .frame(maxWidth: .infinity, alignment: msg.role == .user ? .trailing : .leading)

            ForEach(msg.corrections) { c in
                Text("\(c.original) → \(c.corrected)")
                    .font(SF.caption(13))
                    .foregroundStyle(SF.turn)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                Text(c.explanation)
                    .font(SF.ui(12))
                    .foregroundStyle(SF.muted)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }
}
