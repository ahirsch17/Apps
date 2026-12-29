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
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                topBar
                languageStrip
                    .padding(.top, 14)
                talkCard
                    .padding(.top, 22)
                shortcuts
                    .padding(.top, 26)
            }
            .padding(.horizontal, Parla.gutter)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
        .background(Parla.canvas.ignoresSafeArea())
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
                .presentationDragIndicator(.visible)
        }
    }

    // MARK: Top

    private var topBar: some View {
        HStack(spacing: 12) {
            Text(settings.playerName.isEmpty ? "Welcome back" : "Hi, \(settings.playerName)")
                .font(settings.playerName.isEmpty ? Parla.display(32) : Parla.phrase(settings.playerName, 32))
                .foregroundStyle(Parla.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            Button(action: onMenu) {
                CharacterBust(spec: settings.playerLook, expression: .happy)
                    .frame(width: 46, height: 46)
                    .background(Parla.wash)
                    .clipShape(Circle())
                    .overlay(Circle().strokeBorder(Parla.surface, lineWidth: 2))
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Menu: journey, talk, you and settings")
        }
    }

    /// One tap between the languages you study.
    private var languageStrip: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 22) {
                ForEach(settings.myLanguages) { lang in
                    let on = lang == settings.language
                    Button {
                        if !on { settings.language = lang }
                    } label: {
                        HStack(spacing: 7) {
                            Text(lang.flag).font(.system(size: 17))
                            Text(lang.displayName)
                                .font(on ? Parla.uiBold(15) : Parla.ui(15))
                                .foregroundStyle(on ? Parla.ink : Parla.muted)
                        }
                        .padding(.vertical, 10)
                        .overlay(alignment: .bottom) {
                            Capsule().fill(on ? Parla.accent : .clear).frame(height: 2)
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(lang.displayName)
                    .accessibilityIdentifier("study-\(lang.rawValue)")
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
                Button { showLanguages = true } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Parla.accent)
                }
                .buttonStyle(QuietButton(alignment: .leading))
                .accessibilityLabel("Add or edit languages")
            }
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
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
        return VStack(alignment: .leading, spacing: 22) {
            Button(action: onTalk) {
                TalkScene(scene: chapter?.sceneAsset ?? "scene_cafe", spec: spec, speaker: speaker, beat: beat, language: settings.language)
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .contentShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityHidden(true)

            Text(topic?.title ?? "Say hello")
                .font(Parla.display(30))
                .foregroundStyle(Parla.ink)
                .fixedSize(horizontal: false, vertical: true)

            Button(action: onTalk) {
                Label("Talk to \(speaker)", systemImage: "mic.fill")
                    .labelStyle(SpacedLabel())
            }
            .buttonStyle(PrimaryButton())
        }
    }

    // MARK: Everything else

    /// Review, the journey and your room, in one quiet row.
    private var shortcuts: some View {
        let due = phrasebook.dueCount(for: settings.language)
        return VStack(spacing: 0) {
            Hairline()
            HStack(spacing: 0) {
                if due > 0 {
                    Button { reviewing = true } label: {
                        shortcut("Review", symbol: "arrow.clockwise", note: "\(min(due, 99))")
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Review \(min(due, 99)) line\(due == 1 ? "" : "s")")
                }
                NavigationLink {
                    PathOverviewView(compact: true)
                        .toolbar(.visible, for: .navigationBar)
                } label: {
                    shortcut("Journey", symbol: "map")
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Your journey")
                .accessibilityHint(afterLine)
                NavigationLink {
                    RoomView()
                } label: {
                    shortcut("Room", symbol: "house")
                        .scaleEffect(pop ? 1.06 : 1)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Your room")
                .accessibilityHint("\(life.homeTier.title). You have \(settings.moneyLabel).")
            }
            .padding(.top, 12)
        }
    }

    private func shortcut(_ title: String, symbol: String, note: String? = nil) -> some View {
        VStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 19, weight: .regular))
                .foregroundStyle(Parla.ink)
                .frame(height: 24)
                .overlay(alignment: .topTrailing) {
                    if let note {
                        Text(note)
                            .font(Parla.uiBold(11))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6)
                            .frame(minWidth: 18, minHeight: 18)
                            .background(Parla.turn, in: Capsule())
                            .fixedSize()
                            .offset(x: 14, y: -8)
                    }
                }
            Text(title)
                .font(Parla.caption(14))
                .foregroundStyle(Parla.muted)
        }
        .frame(maxWidth: .infinity, minHeight: 64)
        .contentShape(Rectangle())
    }

    private var afterLine: String {
        let topics = SpeakPath.topics(for: settings.language).filter { !settings.passedScenes.contains($0.id) }
        guard topics.count > 1 else { return topics.isEmpty ? "Every conversation is done" : "This is the last one" }
        return "After this: \(topics[1].title)"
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
            // Half-body framing on the left. The line she's saying sits beside her, clear of her face.
            let figure = h * 1.55
            ZStack(alignment: .topLeading) {
                Image(Locations.resolve(scene))
                    .resizable()
                    .scaledToFill()
                    .frame(width: w, height: h)
                    .clipped()
                CharacterView(spec: spec, pose: .stand, expression: .happy, alive: true)
                    .frame(width: figure * 200 / 440, height: figure)
                    .position(x: w * 0.28, y: 22 + figure / 2)
                if let beat {
                    SpeechBubble(speaker: speaker, text: beat.ask, tail: .left, language: language, lines: 3)
                        .frame(maxWidth: w * 0.48, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                        .padding(.top, h * 0.14)
                        .padding(.trailing, 16)
                }
            }
            .frame(width: w, height: h)
            .clipped()
        }
        .frame(height: 300)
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
            VStack(alignment: .leading, spacing: 18) {
                room
                header
                if life.homeTier.next != nil { fixCard }
                ladderCard
            }
            .padding(.horizontal, Parla.gutter)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
        .background(Parla.canvas.ignoresSafeArea())
        .overlay(alignment: .top) { HomeToast(text: toast) }
        .navigationTitle("Your room")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 8) {
                Text(life.homeTier.title)
                    .font(Parla.display(26))
                    .foregroundStyle(Parla.ink)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 12)
            Text(settings.moneyLabel)
                .font(Parla.display(22))
                .foregroundStyle(Parla.success)
                .fixedSize()
                .accessibilityLabel("You have \(settings.moneyLabel)")
        }
    }

    private var room: some View {
        RoomScene(life: life, look: settings.playerLook, showsTitle: false)
            .id(life.homeTier)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .scaleEffect(pop ? 1.035 : 1)
            .animation(.spring(response: 0.45, dampingFraction: 0.72), value: life.homeTier)
    }

    // MARK: Fix up

    private var fixCard: some View {
        let items = life.fixItems
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("Make it yours")
                    .font(Parla.display(22))
                    .foregroundStyle(Parla.ink)
                Spacer()
                Text("\(life.fixedCount) of \(items.count)")
                    .font(Parla.ui(14))
                    .foregroundStyle(life.fixedUp ? Parla.success : Parla.muted)
            }
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                ForEach(items) { item in fixTile(item) }
            }
        }
    }

    private func fixTile(_ item: HomeUpgrade) -> some View {
        let owned = life.owns(item.id)
        let affordable = life.money >= item.cost
        return Button {
            buy(item)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: owned ? "checkmark.circle.fill" : item.symbol)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(owned ? Parla.success : Parla.accent)
                    Spacer()
                    Text(owned ? "Yours" : (item.cost == 0 ? "Free" : Money.label(item.cost)))
                        .font(Parla.uiBold(13))
                        .foregroundStyle(owned ? Parla.success : (affordable ? Parla.accent : Parla.muted))
                }
                Text(item.title)
                    .font(Parla.caption(15))
                    .foregroundStyle(Parla.ink)
                    .lineLimit(1)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 74, alignment: .leading)
            .background(owned ? Parla.successSoft : Parla.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(owned ? "\(item.title), yours" : "\(item.title), \(item.cost == 0 ? "free" : Money.label(item.cost))")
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
            if let next {
                HStack(spacing: 12) {
                    Image(next.asset)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 56, height: 56)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Next: \(next.title)")
                            .font(Parla.caption(16))
                            .foregroundStyle(Parla.ink)
                        Text(life.fixedUp ? "Save \(Money.label(next.cost))" : "Finish this room, then save \(Money.label(next.cost))")
                            .font(Parla.ui(13))
                            .foregroundStyle(Parla.muted)
                    }
                    Spacer(minLength: 0)
                }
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
                    .buttonStyle(PrimaryButton())
                }
            } else {
                Text("You made it: \(TownStory.current.dreamHome.title.lowercased()).")
                    .font(Parla.display(22))
                    .foregroundStyle(Parla.ink)
            }
            NavigationLink { HomeView() } label: {
                Text("Furniture and paint")
                    .font(Parla.caption(15))
                    .foregroundStyle(Parla.muted)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            .buttonStyle(.plain)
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

    private var more: [Language] {
        Language.offered.filter { !settings.myLanguages.contains($0) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(settings.myLanguages) { lang in row(lang) }
                        .onDelete { offsets in
                            let list = settings.myLanguages
                            offsets.map { list[$0] }.forEach(settings.stopStudying)
                        }
                } header: {
                    Text("Studying").font(Parla.caption(13))
                } footer: {
                    Text("Each language keeps its own story. Swipe left to remove one.").font(Parla.ui(13))
                }
                if !more.isEmpty {
                    Section {
                        ForEach(more) { lang in row(lang, adding: true) }
                    } header: {
                        Text("Add a language").font(Parla.caption(13))
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Parla.canvas)
            .navigationTitle("Your languages")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
    }

    private func row(_ lang: Language, adding: Bool = false) -> some View {
        let info = settings.summary(for: lang)
        let current = lang == settings.language
        return Button {
            dismiss()
            if !current { settings.language = lang }
        } label: {
            HStack(spacing: 12) {
                Text(lang.flag).font(.system(size: 28))
                VStack(alignment: .leading, spacing: 2) {
                    Text(lang.displayName)
                        .font(Parla.uiBold(17))
                        .foregroundStyle(Parla.ink)
                    if !lang.canListen {
                        Text("Speech recognition isn’t available on this iPhone.")
                            .font(Parla.ui(14)).foregroundStyle(Parla.muted)
                    } else if info.started {
                        Text("\(info.placesDone) \(info.placesDone == 1 ? "conversation" : "conversations") done")
                            .font(Parla.ui(14)).foregroundStyle(Parla.muted)
                    } else if !adding {
                        Text("Ready to start")
                            .font(Parla.ui(14)).foregroundStyle(Parla.muted)
                    }
                }
                Spacer()
                if adding {
                    Image(systemName: "plus").font(.system(size: 15, weight: .medium)).foregroundStyle(Parla.accent)
                } else if current {
                    Image(systemName: "checkmark").font(.system(size: 15, weight: .bold)).foregroundStyle(Parla.accent)
                }
            }
            .opacity(lang.canListen || current ? 1 : 0.5)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!lang.canListen && !current)
        .deleteDisabled(current)
        .accessibilityAddTraits(current ? .isSelected : [])
    }
}

struct SpacedLabel: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 10) { configuration.icon; configuration.title }
    }
}
