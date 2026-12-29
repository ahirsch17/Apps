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
                if !settings.canUseAI {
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
                if settings.canUseAI && !conversation.isCallBlockingText && conversation.phase != .report {
                    ToolbarItem(placement: .topBarTrailing) { ReportReplyButton() }
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button("New chat") { Task { await conversation.startText() } }
                            Button("End & recap", role: .destructive) { Task { await conversation.hangUp() } }
                        } label: { Image(systemName: "ellipsis.circle") }
                        .accessibilityLabel("Chat options")
                    }
                }
            }
            .task {
                if settings.canUseAI {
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
                .font(Parla.display(26))
                .foregroundStyle(Parla.ink)
            Text("Chat uses your own OpenAI key. Lessons work without one.")
                .font(Parla.ui(15))
                .foregroundStyle(Parla.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button("Set up AI conversations") { onNeedKey() }
                .buttonStyle(PrimaryButton())
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Parla.bg)
    }

    private var callBusy: some View {
        VStack(spacing: 16) {
            Image(systemName: "phone.fill")
                .font(.system(size: 36))
                .foregroundStyle(Parla.accent)
            Text("Another conversation is open")
                .font(Parla.display(26))
                .foregroundStyle(Parla.ink)
            Text("Finish that conversation first, then come back to Chat.")
                .font(Parla.ui(15))
                .foregroundStyle(Parla.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Parla.bg)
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
                            ProgressView().tint(Parla.accent).padding().id("load")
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
                Text(err).font(Parla.ui(13)).foregroundStyle(Parla.danger)
                    .multilineTextAlignment(.center).padding(.horizontal)
                if conversation.messages.isEmpty {
                    Button("Try again") { Task { await conversation.startText() } }
                        .font(Parla.uiBold(15))
                        .padding(.top, 6)
                }
            }

            if conversation.phase == .listening {
                Text(conversation.liveTranscript.isEmpty ? "Listening…" : conversation.liveTranscript)
                    .font(Parla.ui(16))
                    .foregroundStyle(Parla.accent)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                Text("Take your time. Tap Done speaking when you're finished.")
                    .font(Parla.caption(13))
                    .foregroundStyle(Parla.muted)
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
            .buttonStyle(PrimaryButton(filled: conversation.phase == .listening, tint: conversation.phase == .listening ? Parla.turn : Parla.accent))
            .disabled(conversation.phase == .thinking || conversation.phase == .connecting || conversation.phase == .tutorSpeaking)
            .padding(.horizontal, 16)
            .padding(.top, 8)

            if conversation.phase != .listening {
                Text("Tap Speak to answer out loud, or type below.")
                    .font(Parla.caption(13))
                    .foregroundStyle(Parla.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.top, 6)
            }

            HStack(spacing: 10) {
                Button {
                    Task { await conversation.skipTrySomething() }
                } label: {
                    Image(systemName: "forward.fill")
                        .foregroundStyle(Parla.ink)
                        .frame(width: 44, height: 44)
                        .background(Parla.surface)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Parla.line.opacity(0.5), lineWidth: 0.5))
                }
                .disabled(conversation.messages.isEmpty || ![.idle, .listening, .tutorSpeaking].contains(conversation.phase))
                .accessibilityLabel("I'm stuck")

                TextField("Message in \(settings.language.displayName)…", text: $draft, axis: .vertical)
                    .lineLimit(1...4)
                    .padding(12)
                    .background(Parla.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Parla.line.opacity(0.5), lineWidth: 0.5)
                    )

                Button {
                    let t = draft
                    draft = ""
                    Task { await conversation.sendText(t) }
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(Parla.accent)
                }
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || conversation.phase == .thinking)
            }
            .padding(12)
            .background(Parla.bg)
        }
        .background(Parla.bg)
    }

    private func bubble(_ msg: ChatMessage) -> some View {
        VStack(alignment: msg.role == .user ? .trailing : .leading, spacing: 6) {
            if msg.role == .tutor {
                Text("\(settings.character.name) · AI")
                    .font(Parla.caption(12))
                    .foregroundStyle(Parla.muted)
            }
            Text(msg.text)
                .font(Parla.ui(17))
                .padding(12)
                .background(msg.role == .user ? Parla.accent : Parla.surface)
                .foregroundStyle(msg.role == .user ? Color.white : Parla.ink)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(msg.role == .user ? Color.clear : Parla.line, lineWidth: 1)
                )
                .frame(maxWidth: .infinity, alignment: msg.role == .user ? .trailing : .leading)

            ForEach(msg.corrections) { c in
                Text("\(c.original) → \(c.corrected)")
                    .font(Parla.caption(13))
                    .foregroundStyle(Parla.turn)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                Text(c.explanation)
                    .font(Parla.ui(12))
                    .foregroundStyle(Parla.muted)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }
}
