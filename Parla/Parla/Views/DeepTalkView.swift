import SwiftUI

/// Deep talk: one open conversation per big question. A tutor argues back, then an examiner rates the learner.
struct DeepTalkView: View {
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var conversation: ConversationController
    var onNeedKey: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if let topic = conversation.deepTopic, let result = conversation.deepResult {
                DeepResultView(topic: topic, result: result)
            } else if conversation.deepTopic != nil, conversation.deepAssessFailed {
                assessFailed
            } else if let topic = conversation.deepTopic {
                ActiveCallView()
                    .safeAreaInset(edge: .top) {
                        Text(topic.title)
                            .font(Parla.uiBold(15))
                            .foregroundStyle(Parla.ink)
                            .padding(.vertical, 8)
                            .frame(maxWidth: .infinity)
                            .background(Parla.surface.opacity(0.95))
                    }
            } else {
                topicList
            }
        }
        .navigationTitle("Deep talk")
        .navigationBarTitleDisplayMode(.inline)
        .background(Parla.bg.ignoresSafeArea())
        // Leaving mid-talk would keep the mic open with nothing on screen. End, Back to topics, or Discard leave instead.
        .navigationBarBackButtonHidden(conversation.deepTopic != nil)
        .interactiveDismissDisabled(conversation.deepTopic != nil)
        .onDisappear { conversation.abandonDeep() }
    }

    /// Shown when the examiner call fails. The talk is kept, so the rating can be retried.
    private var assessFailed: some View {
        VStack(spacing: 16) {
            Text("The rating didn't come through")
                .font(Parla.uiBold(20))
                .foregroundStyle(Parla.ink)
            if let err = conversation.error {
                Text(err)
                    .font(Parla.ui(14))
                    .foregroundStyle(Parla.muted)
                    .multilineTextAlignment(.center)
            }
            Button("Try the rating again") {
                Task { await conversation.retryDeepAssessment() }
            }
            .buttonStyle(PrimaryButton())
            Button("Discard this talk") { conversation.dismissDeepResult() }
                .buttonStyle(PrimaryButton(filled: false))
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// Another conversation is mid-turn or has a recap waiting. Starting here would throw it away.
    private var otherSessionBusy: Bool {
        conversation.deepTopic == nil && conversation.phase != .idle
    }

    private var topicList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Big questions, open talk")
                    .font(Parla.uiBold(20))
                    .foregroundStyle(Parla.ink)
                Text("Pick a question. An AI tutor will debate you, then rate your level. A C1 or C2 after at least \(DeepTalk.minLearnerTurns) of your own turns counts as a pass.")
                    .font(Parla.ui(15))
                    .foregroundStyle(Parla.muted)
                    .lineSpacing(2)

                if !settings.canUseAI {
                    VStack(spacing: 12) {
                        Text("Deep talk needs an OpenAI key")
                            .font(Parla.uiBold(17))
                            .foregroundStyle(Parla.ink)
                        Button("Set up AI conversations") { onNeedKey() }
                            .buttonStyle(PrimaryButton(filled: false))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(16)
                    .background(Parla.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }

                if let err = conversation.error {
                    Text(err)
                        .font(Parla.ui(14))
                        .foregroundStyle(Parla.danger)
                }

                if otherSessionBusy {
                    Text("Finish your other conversation first, then start a talk here.")
                        .font(Parla.ui(14))
                        .foregroundStyle(Parla.muted)
                }

                ForEach(DeepLibrary.topics) { topic in
                    topicRow(topic)
                }

                Text("\(settings.deep.vocab.count) phrases saved from your talks")
                    .font(Parla.caption(13))
                    .foregroundStyle(Parla.muted)
                    .padding(.top, 4)
            }
            .padding(20)
            .padding(.bottom, 28)
        }
    }

    private func topicRow(_ topic: DeepTopic) -> some View {
        let key = settings.deepKey(topic.id)
        let rating = settings.deep.ratings[key]
        let passed = settings.deep.passed.contains(key)
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(topic.title)
                    .font(Parla.uiBold(17))
                    .foregroundStyle(Parla.ink)
                Spacer()
                StageChip(
                    text: rating.map { passed ? "\($0), passed" : $0 } ?? "Not yet",
                    tone: passed ? .success : (rating == nil ? .neutral : .turn)
                )
            }
            Text(topic.prompt)
                .font(Parla.ui(15))
                .foregroundStyle(Parla.muted)
                .lineSpacing(2)
            Button("Start talk") {
                Task { await conversation.startDeep(topic) }
            }
            .buttonStyle(PrimaryButton())
            .disabled(!settings.canUseAI || otherSessionBusy)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Parla.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Parla.line.opacity(0.5), lineWidth: 0.5)
        )
    }
}

/// Shows the examiner's rating and what to practice next.
struct DeepResultView: View {
    @EnvironmentObject private var conversation: ConversationController
    let topic: DeepTopic
    let result: DeepAssessment

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                StageChip(
                    text: result.passed ? "Passed" : "Not yet",
                    tone: result.passed ? .success : .turn
                )
                Text(result.rating)
                    .font(Parla.display(40))
                    .foregroundStyle(result.passed ? Parla.success : Parla.ink)
                Text(verdict)
                    .font(Parla.ui(16))
                    .foregroundStyle(Parla.muted)
                    .lineSpacing(2)

                if !result.summary.isEmpty {
                    Text(result.summary)
                        .font(Parla.ui(16))
                        .foregroundStyle(Parla.ink)
                        .lineSpacing(2)
                }

                let scores = [("Fluency", result.fluency), ("Accuracy", result.accuracy), ("Range", result.range), ("Coherence", result.coherence)]
                    .filter { $0.1 > 0 }
                if !scores.isEmpty {
                    HStack(spacing: 10) {
                        ForEach(scores, id: \.0) { scoreChip($0.0, $0.1) }
                    }
                }

                section("What worked", result.strengths, Parla.success)
                section("Practice next", result.gaps, Parla.turn)

                VStack(spacing: 12) {
                    Button("Back to topics") { conversation.dismissDeepResult() }
                        .buttonStyle(PrimaryButton())
                    if !result.passed {
                        Button("Try this one again") {
                            let again = topic
                            conversation.dismissDeepResult()
                            Task { await conversation.startDeep(again) }
                        }
                        .buttonStyle(PrimaryButton(filled: false))
                    }
                }
                .padding(.top, 6)
            }
            .padding(20)
            .padding(.bottom, 28)
        }
        .background(Parla.bg.ignoresSafeArea())
        .toolbar { ToolbarItem(placement: .topBarTrailing) { ReportReplyButton() } }
    }

    private var verdict: String {
        if result.passed {
            return "You held a real argument at this level. Take on another question."
        }
        if result.rating == "Unrated" {
            return "The examiner couldn't rate this one. Try again."
        }
        if DeepTalk.passingRatings.contains(result.rating), result.learnerTurns < DeepTalk.minLearnerTurns {
            return "That sounded like \(result.rating), but a pass needs at least \(DeepTalk.minLearnerTurns) of your own turns. You had \(result.learnerTurns)."
        }
        return "Not yet. C1 takes a sustained argument with few English gaps. Keep going."
    }

    private func scoreChip(_ label: String, _ value: Int) -> some View {
        VStack(spacing: 4) {
            Text("\(value)/5")
                .font(Parla.uiBold(18))
                .foregroundStyle(Parla.ink)
            Text(label)
                .font(Parla.caption(13))
                .foregroundStyle(Parla.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Parla.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Parla.line.opacity(0.5), lineWidth: 0.5)
        )
    }

    @ViewBuilder
    private func section(_ title: String, _ items: [String], _ color: Color) -> some View {
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(Parla.uiBold(16))
                    .foregroundStyle(color)
                ForEach(items, id: \.self) { item in
                    Text(item)
                        .font(Parla.ui(15))
                        .foregroundStyle(Parla.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Parla.surface)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Parla.line.opacity(0.5), lineWidth: 0.5)
            )
        }
    }
}
