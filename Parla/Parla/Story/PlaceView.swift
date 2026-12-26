import SwiftUI
import UIKit

/// The main screen: your place. You go to work from here, and the pay comes back here.
struct PlaceView: View {
    @EnvironmentObject private var settings: SettingsStore
    /// What the last shift paid, shown once when you get home.
    @Binding var homecoming: Int?
    var onWork: () -> Void
    var onMenu: () -> Void

    @State private var showLanguages = false
    @State private var toast: String?
    @State private var pop = false

    private var life: LifeState { settings.life }

    private var passedGeoKinds: Set<String> {
        Set(settings.passedScenes.compactMap { id -> String? in
            guard let dash = id.firstIndex(of: "-") else { return nil }
            return String(id[id.index(after: dash)...])
        })
    }

    var body: some View {
        ZStack {
            SceneBackdrop(sceneKey: "scene_plaza")
                .ignoresSafeArea()
            LinearGradient(colors: [.black.opacity(0.55), .black.opacity(0.25), .black.opacity(0.6)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    topBar
                    header
                    room
                    rentCard
                    if life.homeTier.next != nil { fixCard }
                    ladderCard
                    TownMapView(
                        language: settings.language,
                        currentTopicID: settings.currentTopic?.id,
                        passedKinds: passedGeoKinds,
                        compact: true
                    )
                    .padding(14)
                    .photoCard(cornerRadius: 18)
                    NavigationLink {
                        HomeView()
                    } label: {
                        HStack {
                            Label("Furniture, paint and extras", systemImage: "sofa.fill")
                                .font(Parla.uiBold(15))
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .foregroundStyle(.white)
                        .padding(16)
                        .photoCard(cornerRadius: 18)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
        }
        .safeAreaInset(edge: .bottom) {
            workButton
                .padding(.top, 18)
                .background(
                    LinearGradient(colors: [.clear, .black.opacity(0.55)], startPoint: .top, endPoint: .center)
                        .ignoresSafeArea()
                )
        }
        .overlay(alignment: .top) {
            if let toast {
                Text(toast)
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
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            settings.settleRent()
            welcomeHome()
        }
        .onChange(of: homecoming) { _, _ in welcomeHome() }
        .sheet(isPresented: $showLanguages) {
            LanguageSwitcher()
                .environmentObject(settings)
                .presentationDetents([.medium, .large])
        }
    }

    // MARK: Top

    private var topBar: some View {
        HStack {
            Button { showLanguages = true } label: {
                HStack(spacing: 6) {
                    Text(settings.language.flag)
                    Text(settings.language.displayName)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 11, weight: .bold))
                }
                .font(Parla.uiBold(13))
                .foregroundStyle(.white)
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
                .background {
                    ZStack {
                        Capsule().fill(.ultraThinMaterial)
                        Capsule().fill(Color.black.opacity(0.32))
                    }
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Switch language")
            Spacer()
            Button(action: onMenu) { MenuChip() }
                .buttonStyle(.plain)
                .accessibilityLabel("Menu: journey, talk, you and settings")
        }
        .padding(.top, 8)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(life.homeTier.title)
                .font(Parla.display(32))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.25), radius: 8, y: 2)
            Text(life.district.isEmpty ? life.homeTier.blurb : "\(life.district) · \(life.homeTier.blurb)")
                .font(Parla.ui(14))
                .foregroundStyle(.white.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 4)
    }

    private var room: some View {
        RoomScene(life: life, look: settings.playerLook, showsTitle: false)
            .id(life.homeTier)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.white.opacity(0.25), lineWidth: 1))
            .scaleEffect(pop ? 1.035 : 1)
            .shadow(color: .black.opacity(0.35), radius: 10, y: 4)
            .animation(.spring(response: 0.45, dampingFraction: 0.72), value: life.homeTier)
    }

    // MARK: Rent

    @ViewBuilder
    private var rentCard: some View {
        let rent = life.homeTier.rent
        VStack(alignment: .leading, spacing: 10) {
            if life.rentNotice > 0 {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "envelope.open.fill")
                        .foregroundStyle(Parla.turnOnDark)
                    Text("Rent day. The landlord took \(Money.label(life.rentNotice)).")
                        .font(Parla.uiBold(14))
                        .foregroundStyle(.white)
                    Spacer()
                    Button("OK") { withAnimation { settings.clearRentNotice() } }
                        .font(Parla.uiBold(13))
                        .foregroundStyle(.white)
                }
                Divider().overlay(Color.white.opacity(0.2))
            }
            if rent == 0 {
                Label("No rent. This place is yours.", systemImage: "key.fill")
                    .font(Parla.uiBold(15))
                    .foregroundStyle(.white)
            } else if settings.currentTopic == nil && !life.behindOnRent {
                Label("Rent is paused. Every chapter is done, so review shifts go straight to savings.", systemImage: "pause.circle.fill")
                    .font(Parla.uiBold(15))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
            } else if life.behindOnRent {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color(red: 1.0, green: 0.55, blue: 0.5))
                    Text("You’re \(SettingsStore.euros(-life.money)) behind on rent")
                        .font(Parla.uiBold(16))
                        .foregroundStyle(.white)
                }
                Text("The lights are off until it’s paid. Your next pay goes to the landlord first.")
                    .font(Parla.ui(13))
                    .foregroundStyle(.white.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                let covered = life.money >= rent
                HStack {
                    Label("Rent \(Money.label(rent))", systemImage: "house.fill")
                        .font(Parla.uiBold(16))
                        .foregroundStyle(.white)
                    Spacer()
                    Text(dueLabel)
                        .font(Parla.uiBold(13))
                        .foregroundStyle(covered ? Parla.successOnDark : Parla.turnOnDark)
                }
                ProgressView(value: Double(min(max(life.money, 0), rent)), total: Double(rent))
                    .tint(covered ? Parla.successOnDark : Parla.turnOnDark)
                Text(covered ? "Covered · you have \(settings.moneyLabel)" : "You have \(settings.moneyLabel)")
                    .font(Parla.ui(13))
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
        .padding(16)
        .photoCard(cornerRadius: 18)
    }

    private var dueLabel: String {
        guard let days = settings.daysUntilRent else { return "" }
        switch days {
        case 0: return "Due today"
        case 1: return "Due tomorrow"
        default: return "Due in \(days) days"
        }
    }

    // MARK: Fix up

    private var fixCard: some View {
        let items = life.fixItems
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Fix up this place")
                    .font(Parla.uiBold(16))
                    .foregroundStyle(.white)
                Spacer()
                Text("\(life.fixedCount) of \(items.count)")
                    .font(Parla.uiBold(13))
                    .foregroundStyle(life.fixedUp ? Parla.successOnDark : .white.opacity(0.75))
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                ForEach(items) { item in
                    fixTile(item)
                }
            }
        }
        .padding(16)
        .photoCard(cornerRadius: 18)
    }

    private func fixTile(_ item: HomeUpgrade) -> some View {
        let owned = life.owns(item.id)
        let affordable = !life.behindOnRent && life.money >= item.cost
        return Button {
            buy(item)
        } label: {
            VStack(spacing: 6) {
                Image(systemName: owned ? "checkmark" : item.symbol)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(owned ? .white : (affordable ? Parla.accent : .white.opacity(0.6)))
                    .frame(width: 40, height: 40)
                    .background(owned ? Parla.success : Color.white.opacity(affordable ? 0.92 : 0.15), in: Circle())
                Text(item.title)
                    .font(Parla.uiBold(12))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                    .frame(height: 30)
                Text(owned ? "Done" : (item.cost == 0 ? "Free" : "\(Money.label(item.cost))"))
                    .font(Parla.caption(12))
                    .foregroundStyle(owned ? Parla.successOnDark : (affordable ? Parla.turnOnDark : .white.opacity(0.55)))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(Color.white.opacity(affordable && !owned ? 0.12 : 0.05), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(affordable && !owned ? Parla.turnOnDark.opacity(0.8) : .clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }

    private func buy(_ item: HomeUpgrade) {
        guard !life.owns(item.id) else { return }
        if life.behindOnRent {
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            say("Pay the rent first. Go to work to catch up.")
            return
        }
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
            say("You need \(Money.label(item.cost - life.money)) more. Go to work to earn it.")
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
                        .overlay(Circle().stroke(here ? Parla.turn : Color.white.opacity(0.4), lineWidth: here ? 3 : 1))
                        .saturation(past || here ? 1 : 0.2)
                        .opacity(past || here ? 1 : 0.75)
                    if tier != HomeTier.allCases.last {
                        Capsule()
                            .fill(tier < life.homeTier ? Parla.success : Color.white.opacity(0.3))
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

                requirement(done: life.fixedUp, text: "Fix up this place (\(life.fixedCount) of \(life.fixItems.count))")
                requirement(done: life.money >= next.cost, text: "Save the \(Money.label(next.cost)) deposit (\(settings.moneyLabel) now)")
                if next.rent > 0 {
                    Text("Rent there is \(Money.label(next.rent)) a week.")
                        .font(Parla.ui(12))
                        .foregroundStyle(.white.opacity(0.65))
                } else {
                    Text("No more rent, ever. This is the goal.")
                        .font(Parla.ui(12))
                        .foregroundStyle(.white.opacity(0.65))
                }
                if life.fixedUp && life.money >= next.cost {
                    Button("Move in for \(Money.label(next.cost))") {
                        if settings.upgradeHome() {
                            UINotificationFeedbackGenerator().notificationOccurred(.success)
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.55)) { pop = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) { pop = false }
                            }
                            say("Welcome home — \(life.homeTier.title).")
                        }
                    }
                    .buttonStyle(PrimaryButton(filled: true, tint: Parla.turn))
                }
            } else {
                Text("You made it: \(TownStory.current.dreamHome.title.lowercased()).")
                    .font(Parla.display(20))
                    .foregroundStyle(.white)
            }
        }
        .padding(16)
        .photoCard(cornerRadius: 18)
    }

    private func requirement(done: Bool, text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(done ? Parla.successOnDark : .white.opacity(0.6))
            Text(text)
                .font(Parla.ui(14))
                .foregroundStyle(.white)
        }
    }

    // MARK: Work

    private var workButton: some View {
        let chapter = settings.currentChapter
        let index = settings.currentTopic.flatMap { t in SpeakPath.topics(for: settings.language).firstIndex { $0.id == t.id } }
        return Button(action: onWork) {
            HStack(spacing: 14) {
                Image(systemName: "figure.walk")
                    .font(.system(size: 22, weight: .semibold))
                    .frame(width: 44, height: 44)
                    .background(Color.white.opacity(0.2), in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text("Go to work")
                        .font(Parla.uiBold(19))
                    if let chapter, let index, settings.currentTopic != nil {
                        Text("\(chapter.title) with \(settings.character.name) · pays \(Money.label(RewardCalculator.basePay(chapterIndex: index)))+")
                            .font(Parla.ui(13))
                            .opacity(0.9)
                            .lineLimit(1)
                    } else {
                        Text("Review shift with \(settings.character.name)")
                            .font(Parla.ui(13))
                            .opacity(0.9)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 15, weight: .bold))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Parla.accent, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: .black.opacity(0.3), radius: 8, y: 3)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
        .padding(.bottom, 6)
    }

    private func welcomeHome() {
        guard let earned = homecoming else { return }
        homecoming = nil
        settings.settleRent()
        guard earned > 0 else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        withAnimation(.spring(response: 0.35, dampingFraction: 0.55)) { pop = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { pop = false }
        }
        say("+\(Money.label(earned)) from your shift")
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
                    Text("Every language is its own town, with its own money, home and story. Switching never loses progress.")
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
                        .font(Parla.uiBold(16))
                        .foregroundStyle(Parla.ink)
                    Text(!lang.canListen
                         ? "Coming soon. iPhone can’t hear \(lang.displayName) yet."
                         : info.started
                         ? "\(info.home.title(in: lang)) · \(TownStory.of(lang).currency.label(info.money)) · \(info.placesDone) \(info.placesDone == 1 ? "place" : "places") done"
                         : "Start fresh: a new town and a new friend")
                        .font(Parla.ui(13))
                        .foregroundStyle(Parla.muted)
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
