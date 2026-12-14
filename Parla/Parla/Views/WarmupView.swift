import SwiftUI

/// Silent warm-up before a place's speaking drill. Quick rounds, no mic. XP and stars only.
struct WarmupView: View {
    @EnvironmentObject private var settings: SettingsStore
    @Environment(\.dismiss) private var dismiss
    let topic: PathTopic

    @State private var active: WarmupGame?

    var body: some View {
        NavigationStack {
            ZStack {
                Parla.bg.ignoresSafeArea()
                if let game = active {
                    WarmupRoundView(game: game, topic: topic) { active = nil }
                } else {
                    menu
                }
            }
            .navigationTitle("Warm up")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .font(Parla.uiBold(16))
                }
            }
        }
    }

    private var menu: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Warm up for \(topic.title)")
                    .font(Parla.uiBold(20))
                    .foregroundStyle(Parla.ink)
                Text("Quick silent rounds. They earn XP, and beating your best stars pays a bonus. They don't replace saying the lines out loud.")
                    .font(Parla.ui(15))
                    .foregroundStyle(Parla.muted)
                    .lineSpacing(2)

                ForEach(WarmupGame.allCases.filter { $0.isAvailable(for: settings.language) && WarmupBank.isPlayable($0, topic: topic, language: settings.language) }) { game in
                    gameCard(game)
                }
            }
            .padding(20)
            .padding(.bottom, 28)
        }
    }

    private func gameCard(_ game: WarmupGame) -> some View {
        let stars = settings.warmupBest[game.key(for: topic, language: settings.language)] ?? 0
        let due = settings.reviewIDs(for: game, topic: topic).count
        return Button {
            active = game
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(game.title)
                        .font(Parla.uiBold(17))
                        .foregroundStyle(Parla.ink)
                    Spacer()
                    if due > 0 {
                        StageChip(text: "\(due) to review", tone: .turn)
                    }
                    StarRow(count: stars, size: 16)
                }
                Text(game.blurb(for: settings.language))
                    .font(Parla.ui(15))
                    .foregroundStyle(Parla.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(16)
            .background(Parla.surface)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Parla.line, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

/// One round: questions one at a time, then a result card with stars.
private struct WarmupRoundView: View {
    @EnvironmentObject private var settings: SettingsStore
    @StateObject private var tts = SpeechSynthesisService()
    let game: WarmupGame
    let topic: PathTopic
    var onExit: () -> Void

    @State private var questions: [WarmupQuestion] = []
    @State private var index = 0
    @State private var correct = 0
    @State private var streak = 0
    @State private var bestStreak = 0
    @State private var earned = 0
    @State private var chosen: String?
    @State private var lockedIn = false
    @State private var result: WarmupResult?

    var body: some View {
        Group {
            if let result {
                resultView(result)
            } else if let question = current {
                questionView(question)
            } else {
                VStack(spacing: 16) {
                    Text("Nothing to play here yet.")
                        .font(Parla.ui(16))
                        .foregroundStyle(Parla.muted)
                    Button("Back", action: onExit)
                        .buttonStyle(PrimaryButton(filled: false))
                }
                .padding(24)
            }
        }
        .onAppear {
            if questions.isEmpty { start() }
        }
        .task(id: "\(index)-\(questions.count)") {
            if let audio = current?.audio {
                speak(audio)
            }
        }
        .onDisappear { tts.stop(invokeFinish: false) }
    }

    private var current: WarmupQuestion? {
        questions.indices.contains(index) ? questions[index] : nil
    }

    private func start() {
        questions = WarmupBank.questions(
            for: game,
            topic: topic,
            language: settings.language,
            due: settings.reviewIDs(for: game, topic: topic)
        )
        index = 0
        correct = 0
        streak = 0
        bestStreak = 0
        earned = 0
        chosen = nil
        lockedIn = false
        result = nil
    }

    private func speak(_ line: String) {
        tts.speak(line, language: settings.language, pace: settings.relationshipStage)
    }

    private func questionView(_ question: WarmupQuestion) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("\(index + 1) of \(questions.count)")
                        .font(Parla.caption(13))
                        .foregroundStyle(Parla.muted)
                    Spacer()
                    if question.isReview {
                        StageChip(text: "Review", tone: .turn)
                    }
                    if streak >= 2 {
                        StageChip(text: "Streak \(streak)", tone: .accent)
                    }
                }
                ProgressView(value: Double(index), total: Double(max(questions.count, 1)))
                    .tint(Parla.accent)

                Text(question.prompt)
                    .font(Parla.display(28))
                    .foregroundStyle(Parla.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if let cue = question.cue {
                    Text(cue)
                        .font(Parla.ui(15))
                        .foregroundStyle(Parla.muted)
                }
                if let audio = question.audio {
                    Button {
                        speak(audio)
                    } label: {
                        Label("Play again", systemImage: "speaker.wave.2.fill")
                            .font(Parla.uiBold(15))
                            .foregroundStyle(Parla.accent)
                    }
                    .buttonStyle(.plain)
                }

                ForEach(question.options, id: \.self) { option in
                    optionButton(option, for: question)
                }

                if chosen != nil {
                    if lockedIn {
                        Text("Locked in. Two right in a row, so this one stops coming back.")
                            .font(Parla.uiBold(14))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Parla.success.opacity(0.92), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    Text(feedback(for: question))
                        .font(Parla.ui(15))
                        .foregroundStyle(Parla.ink)
                        .lineSpacing(2)
                        .padding(.top, 4)
                    Button(index + 1 == questions.count ? "See result" : "Next") {
                        advance()
                    }
                    .buttonStyle(PrimaryButton())
                }
            }
            .padding(20)
            .padding(.bottom, 28)
        }
    }

    private func optionButton(_ option: String, for question: WarmupQuestion) -> some View {
        Button {
            choose(option, for: question)
        } label: {
            Text(option)
                .font(Parla.uiBold(17))
                .foregroundStyle(Parla.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(fill(for: option, question: question))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Parla.line, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .disabled(chosen != nil)
    }

    private func fill(for option: String, question: WarmupQuestion) -> Color {
        guard chosen != nil else { return Parla.surface }
        if option == question.answer { return Parla.success.opacity(0.22) }
        if option == chosen { return Parla.danger.opacity(0.16) }
        return Parla.surface
    }

    private func choose(_ option: String, for question: WarmupQuestion) {
        guard chosen == nil else { return }
        chosen = option
        lockedIn = settings.noteWarmupAnswer(itemID: question.itemID, correct: option == question.answer)
        if option == question.answer {
            correct += 1
            streak += 1
            bestStreak = max(bestStreak, streak)
            earned += WarmupBank.xp(forStreak: streak)
        } else {
            streak = 0
        }
    }

    private func feedback(for question: WarmupQuestion) -> String {
        chosen == question.answer
            ? "Right. \(question.explanation)"
            : "Not quite. \(question.explanation)"
    }

    private func advance() {
        if index + 1 < questions.count {
            index += 1
            chosen = nil
            lockedIn = false
        } else {
            result = settings.recordWarmup(
                key: game.key(for: topic, language: settings.language),
                correct: correct,
                total: questions.count,
                earned: earned
            )
        }
    }

    private func resultView(_ result: WarmupResult) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            StarRow(count: result.stars, size: 34)
            Text("\(correct) of \(questions.count) right")
                .font(Parla.display(30))
                .foregroundStyle(Parla.ink)
            Text(praise(for: result.stars))
                .font(Parla.ui(16))
                .foregroundStyle(Parla.muted)
                .lineSpacing(2)
            if result.improved {
                StageChip(text: "New best", tone: .success)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("+\(result.xpEarned) XP")
                    .font(Parla.uiBold(16))
                    .foregroundStyle(Parla.accent)
                if bestStreak >= 2 {
                    Text("Longest streak: \(bestStreak)")
                        .font(Parla.ui(14))
                        .foregroundStyle(Parla.muted)
                }
            }

            VStack(spacing: 12) {
                Button("Play again") { start() }
                    .buttonStyle(PrimaryButton())
                Button("Back to games", action: onExit)
                    .buttonStyle(PrimaryButton(filled: false))
            }
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
    }

    private func praise(for stars: Int) -> String {
        switch stars {
        case 3: return "Sharp. Your head is ready for the lines."
        case 2: return "Solid. A few more lines out loud and it sticks."
        case 1: return "Getting there. One more round before you speak."
        default: return "Rough round. Play again, no pressure."
        }
    }
}

/// Filled and empty stars, from 0 to 3.
struct StarRow: View {
    let count: Int
    var size: CGFloat = 14

    var body: some View {
        HStack(spacing: 3) {
            ForEach(1...3, id: \.self) { i in
                Image(systemName: i <= count ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundStyle(i <= count ? Color(red: 0.93, green: 0.70, blue: 0.22) : Parla.faint)
            }
        }
        .accessibilityLabel("\(count) of 3 stars")
    }
}
