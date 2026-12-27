import SwiftUI
import UIKit

/// The main screen: who you talk to next. Your room sits below it, as what the talking earns.
struct PlaceView: View {
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var phrasebook: PhrasebookStore
    /// What the last conversation earned, shown once when you get back.
    @Binding var homecoming: Int?
    var onTalk: () -> Void
    var onMenu: () -> Void

    @State private var showLanguages = false
    @State private var reviewing = false
    @State private var toast: String?
    @State private var pop = false

    private var life: LifeState { settings.life }

    var body: some View {
        ZStack {
            Parla.surface.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    topBar
                    talkCard
                    reviewCard
                    journeyRow
                    roomCard
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
        }
        .overlay(alignment: .top) { HomeToast(text: toast) }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear(perform: welcomeBack)
        .onChange(of: homecoming) { _, _ in welcomeBack() }
        .fullScreenCover(isPresented: $reviewing) {
            ReviewView(onDone: { earned in
                reviewing = false
                if earned > 0 { say("+\(Money.label(earned)) for keeping your lines fresh") }
            })
            .environmentObject(settings)
            .environmentObject(phrasebook)
        }
        .sheet(isPresented: $showLanguages) {
            LanguageSwitcher()
                .environmentObject(settings)
                .presentationDetents([.medium, .large])
        }
    }

    // MARK: Top

    private var topBar: some View {
        HStack(spacing: 12) {
            Image("Wordmark")
                .resizable()
                .scaledToFit()
                .frame(height: 30)
                .accessibilityLabel("Parla")
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            // The flag alone when the name and the money don't both fit.
            ViewThatFits(in: .horizontal) {
                languageButton(named: true)
                languageButton(named: false)
            }
            Button(action: onMenu) { MenuChip() }
                .buttonStyle(.plain)
                .fixedSize()
                .accessibilityLabel("Menu: journey, talk, you and settings")
        }
        .padding(.top, 8)
    }

    private func languageButton(named: Bool) -> some View {
        Button { showLanguages = true } label: {
            HStack(spacing: 6) {
                Text(settings.language.flag)
                if named { Text(settings.language.displayName).lineLimit(1) }
                Image(systemName: "chevron.down")
                    .font(.system(size: 11, weight: .bold))
            }
            .font(Parla.uiBold(16))
            .foregroundStyle(Parla.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Learning \(settings.language.displayName). Switch language")
    }

    // MARK: Review

    /// Lines you learned, coming back right before you'd forget them.
    @ViewBuilder
    private var reviewCard: some View {
        let due = phrasebook.dueCount(for: settings.language)
        if due > 0 {
            Button { reviewing = true } label: {
                HStack(spacing: 14) {
                    Text("\(min(due, 99))")
                        .font(Parla.display(26))
                        .foregroundStyle(.white)
                        .frame(width: 54, height: 54)
                        .background(Parla.turn, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(due == 1 ? "line is fading" : "lines are fading")
                            .font(Parla.uiBold(18))
                            .foregroundStyle(Parla.ink)
                        Text("Say \(due == 1 ? "it" : "them") once to keep \(due == 1 ? "it" : "them")")
                            .font(Parla.ui(15))
                            .foregroundStyle(Parla.muted)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Parla.faint)
                }
                .padding(12)
                .background(Parla.canvas, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: The next conversation

    private var talkCard: some View {
        // Once the course is done, old conversations come round again.
        let topic = settings.currentTopic ?? settings.reviewTopic
        let chapter = topic.flatMap { StoryPath.chapter(containing: $0, language: settings.language) }
        let beat = topic?.beats.first
        let speaker = beat.map(\.askSpeaker).flatMap { $0.isEmpty ? nil : $0 } ?? settings.character.name
        let spec = beat.map(\.askCast).flatMap { $0.isEmpty ? nil : Cast.person($0) }
            ?? Cast.guide(for: settings.language, stage: chapter?.characterStage ?? .stranger)
        return VStack(alignment: .leading, spacing: 14) {
            Button(action: onTalk) {
                TalkScene(scene: chapter?.sceneAsset ?? "scene_cafe", spec: spec, speaker: speaker, beat: beat, language: settings.language)
            }
            .buttonStyle(.plain)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(settings.currentTopic == nil ? "Talk again" : settings.passedScenes.isEmpty ? "Your first conversation" : "Your next conversation")
                    .font(Parla.uiBold(14))
                    .foregroundStyle(Parla.accent)
                Text(topic?.title ?? "Say hello")
                    .font(Parla.display(26))
                    .foregroundStyle(Parla.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 16)

            Button(action: onTalk) {
                Label("Talk to \(speaker)", systemImage: "bubble.left.and.bubble.right.fill")
            }
            .buttonStyle(PrimaryButton())
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .background(Parla.canvas)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: What comes after

    @ViewBuilder
    private var journeyRow: some View {
        NavigationLink {
            PathOverviewView(compact: true)
                .toolbar(.visible, for: .navigationBar)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "map.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(Parla.accent)
                    .frame(width: 28)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Your journey")
                        .font(Parla.uiBold(17))
                        .foregroundStyle(Parla.ink)
                    Text(afterLine)
                        .font(Parla.ui(15))
                        .foregroundStyle(Parla.muted)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Parla.faint)
            }
            .padding(14)
            .background(Parla.canvas, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var afterLine: String {
        let topics = SpeakPath.topics(for: settings.language).filter { !settings.passedScenes.contains($0.id) }
        guard topics.count > 1 else { return topics.isEmpty ? "Every conversation is done" : "This is the last one" }
        return "After this: \(topics[1].title)"
    }

    // MARK: Your room

    private var roomCard: some View {
        NavigationLink {
            RoomView()
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Your room")
                            .font(Parla.display(22))
                            .foregroundStyle(Parla.ink)
                        Text("Every conversation earns something for it.")
                            .font(Parla.ui(15))
                            .foregroundStyle(Parla.muted)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Parla.faint)
                }
                RoomScene(life: life, look: settings.playerLook, showsTitle: false)
                    .id(life.homeTier)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .scaleEffect(pop ? 1.035 : 1)
                if let goal = life.nextGoal(), goal.cost > 0 {
                    GoalBar(goal: goal, money: life.money)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func welcomeBack() {
        guard let earned = homecoming else { return }
        homecoming = nil
        guard earned > 0 else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) { pop = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { pop = false }
        }
        say("+\(Money.label(earned)) for your room")
    }

    private func say(_ text: String) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { toast = text }
        Task {
            try? await Task.sleep(nanoseconds: 2_600_000_000)
            await MainActor.run { withAnimation { if toast == text { toast = nil } } }
        }
    }
}

/// The person you talk to next, in their place, already saying the first line.
private struct TalkScene: View {
    let scene: String
    let spec: CharacterSpec
    let speaker: String
    let beat: PathBeat?
    let language: Language

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            // Taller than the card, so it crops to a half-body shot and the face reads first.
            let figure = h * 1.25
            ZStack(alignment: .top) {
                Image(Locations.resolve(scene))
                    .resizable()
                    .scaledToFill()
                    .frame(width: w, height: h)
                    .clipped()
                CharacterView(spec: spec, pose: .talk, expression: .happy, alive: true)
                    .frame(width: figure * 200 / 440, height: figure)
                    .position(x: w * 0.27, y: h * 0.14 + figure / 2)
                if let beat {
                    SpeechBubble(speaker: speaker, text: beat.ask, translation: beat.askEnglish, language: language)
                        .frame(maxWidth: w * 0.52, alignment: .leading)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.trailing, 14)
                        .padding(.top, 18)
                }
            }
            .frame(width: w, height: h)
            .clipped()
        }
        .frame(height: 290)
        .contentShape(Rectangle())
    }
}

/// A short message that drops in at the top and leaves on its own.
private struct HomeToast: View {
    let text: String?

    var body: some View {
        if let text {
            Text(text)
                .font(Parla.uiBold(14))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Parla.success, in: Capsule())
                .padding(.top, 8)
                .padding(.horizontal, 20)
                .transition(.move(edge: .top).combined(with: .opacity))
        }
    }
}

/// Your room and the homes after it. Everything here is a reward: nothing is owed and nothing is taken away.
struct RoomView: View {
    @EnvironmentObject private var settings: SettingsStore
    @State private var toast: String?
    @State private var pop = false

    private var life: LifeState { settings.life }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                room
                header
                if life.homeTier.next != nil { fixCard }
                ladderCard
                NavigationLink {
                    HomeView()
                } label: {
                    HStack {
                        Text("All furniture and paint")
                            .font(Parla.uiBold(16))
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundStyle(Parla.accent)
                    .frame(minHeight: 48)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .background(Parla.surface.ignoresSafeArea())
        .overlay(alignment: .top) { HomeToast(text: toast) }
        .navigationTitle("Your room")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Text(settings.moneyLabel)
                    .font(Parla.uiBold(16))
                    .foregroundStyle(Parla.ink)
                    .accessibilityLabel("You have \(settings.moneyLabel)")
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(life.homeTier.title)
                .font(Parla.display(32))
                .foregroundStyle(Parla.ink)
            Text(life.district.isEmpty ? life.homeTier.blurb : "\(life.district). \(life.homeTier.blurb)")
                .font(Parla.ui(16))
                .foregroundStyle(Parla.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 4)
    }

    private var room: some View {
        RoomScene(life: life, look: settings.playerLook, showsTitle: false)
            .id(life.homeTier)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .scaleEffect(pop ? 1.035 : 1)
            .animation(.spring(response: 0.45, dampingFraction: 0.72), value: life.homeTier)
    }

    // MARK: Fix up

    private var fixCard: some View {
        let items = life.fixItems
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Make it yours")
                    .font(Parla.display(20))
                    .foregroundStyle(Parla.ink)
                Spacer()
                Text("\(life.fixedCount) of \(items.count)")
                    .font(Parla.uiBold(13))
                    .foregroundStyle(life.fixedUp ? Parla.success : Parla.muted)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 2), spacing: 10) {
                ForEach(items) { item in
                    fixTile(item)
                }
            }
        }
    }

    private func fixTile(_ item: HomeUpgrade) -> some View {
        let owned = life.owns(item.id)
        let affordable = life.money >= item.cost
        return Button {
            buy(item)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: owned ? "checkmark" : item.symbol)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(owned ? Parla.success : (affordable ? Parla.accent : Parla.faint))
                    .frame(width: 26)
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .font(Parla.uiBold(15))
                        .foregroundStyle(Parla.ink)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                    Text(owned ? "Done" : (item.cost == 0 ? "Free" : "\(Money.label(item.cost))"))
                        .font(Parla.uiBold(14))
                        .foregroundStyle(owned ? Parla.success : (affordable ? Parla.accent : Parla.muted))
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .background(Parla.canvas, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func buy(_ item: HomeUpgrade) {
        guard !life.owns(item.id) else { return }
        switch settings.buyUpgrade(item) {
        case .bought:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) { pop = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { pop = false }
            }
            say(item.id == "unpack" ? "Unpacked. Your things are out of the box." : "\(item.title): done.")
        case .tooPoor:
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            say("You need \(Money.label(item.cost - life.money)) more. Your next conversation earns it.")
        case .locked, .alreadyOwned:
            break
        }
    }

    // MARK: The ladder to the dream home

    private var ladderCard: some View {
        let next = life.homeTier.next
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                ForEach(HomeTier.allCases, id: \.self) { tier in
                    let here = tier == life.homeTier
                    let past = tier < life.homeTier
                    Image(tier.asset)
                        .resizable()
                        .scaledToFill()
                        .frame(width: here ? 54 : 42, height: here ? 54 : 42)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(here ? Parla.turn : Parla.line, lineWidth: here ? 3 : 1))
                        .saturation(past || here ? 1 : 0.2)
                        .opacity(past || here ? 1 : 0.75)
                    if tier != HomeTier.allCases.last {
                        Capsule()
                            .fill(tier < life.homeTier ? Parla.success : Parla.track)
                            .frame(height: 3)
                    }
                }
            }

            if let next {
                ZStack(alignment: .bottomLeading) {
                    Image(next.asset)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 150)
                        .frame(maxWidth: .infinity)
                        .clipped()
                    LinearGradient(colors: [.clear, .black.opacity(0.75)], startPoint: .center, endPoint: .bottom)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Next: \(next.title)")
                            .font(Parla.display(20))
                            .foregroundStyle(.white)
                        Text(next.blurb)
                            .font(Parla.ui(13))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    .padding(12)
                }
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                requirement(done: life.fixedUp, text: "Make it yours (\(life.fixedCount) of \(life.fixItems.count))")
                requirement(done: life.money >= next.cost, text: "Save \(Money.label(next.cost))")
                if life.fixedUp && life.money >= next.cost {
                    Button("Move in for \(Money.label(next.cost))") {
                        if settings.upgradeHome() {
                            UINotificationFeedbackGenerator().notificationOccurred(.success)
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.55)) { pop = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) { pop = false }
                            }
                            say("Welcome home: \(life.homeTier.title).")
                        }
                    }
                    .buttonStyle(PrimaryButton(filled: true, tint: Parla.turn))
                }
            } else {
                Text("You made it: \(TownStory.current.dreamHome.title.lowercased()).")
                    .font(Parla.display(20))
                    .foregroundStyle(Parla.ink)
            }
        }
    }

    private func requirement(done: Bool, text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(done ? Parla.success : Parla.faint)
            Text(text)
                .font(Parla.ui(16))
                .foregroundStyle(Parla.ink)
        }
    }

    private func say(_ text: String) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { toast = text }
        Task {
            try? await Task.sleep(nanoseconds: 2_600_000_000)
            await MainActor.run { withAnimation { if toast == text { toast = nil } } }
        }
    }
}

/// One town per language, like separate courses. Each keeps its own money, home and story.
struct LanguageSwitcher: View {
    @EnvironmentObject private var settings: SettingsStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(Language.allCases.filter { $0 != settings.nativeLanguage.learnable || $0 == settings.language }) { lang in
                        row(lang)
                    }
                } footer: {
                    Text("Each language has its own town, home and money. Switching never loses progress.")
                }
            }
            .navigationTitle("Your languages")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
    }

    private func row(_ lang: Language) -> some View {
        let info = settings.summary(for: lang)
        let current = lang == settings.language
        return Button {
            if !current { settings.language = lang }
            dismiss()
        } label: {
            HStack(spacing: 12) {
                Text(lang.flag).font(.system(size: 28))
                VStack(alignment: .leading, spacing: 2) {
                    Text(lang.displayName)
                        .font(Parla.uiBold(17))
                        .foregroundStyle(Parla.ink)
                    if !lang.canListen {
                        Text("Coming soon. iPhone can’t hear \(lang.displayName) yet.")
                            .font(Parla.ui(14)).foregroundStyle(Parla.muted)
                    } else if info.started {
                        Text("\(info.placesDone) \(info.placesDone == 1 ? "conversation" : "conversations") done")
                            .font(Parla.ui(14)).foregroundStyle(Parla.muted)
                    }
                }
                Spacer()
                if current {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Parla.accent)
                }
            }
            .opacity(lang.canListen || current ? 1 : 0.5)
        }
        .disabled(!lang.canListen && !current)
    }
}
