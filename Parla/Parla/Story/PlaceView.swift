import SwiftUI
import UIKit

/// The main screen: your place. You go to work from here, and the pay comes back here.
struct PlaceView: View {
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var phrasebook: PhrasebookStore
    /// What the last shift paid, shown once when you get home.
    @Binding var homecoming: Int?
    var onWork: () -> Void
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
                    header
                    room
                    reviewCard
                    rentCard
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
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
        }
        .safeAreaInset(edge: .bottom) {
            workButton
                .padding(.top, 10)
                .background(Parla.surface.ignoresSafeArea())
                .overlay(alignment: .top) { Divider() }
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
        HStack {
            Button { showLanguages = true } label: {
                HStack(spacing: 6) {
                    Text(settings.language.flag)
                    Text(settings.language.displayName)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 11, weight: .bold))
                }
                .font(Parla.uiBold(16))
                .foregroundStyle(Parla.ink)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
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

    // MARK: Rent

    @ViewBuilder
    private var rentCard: some View {
        let rent = life.homeTier.rent
        VStack(alignment: .leading, spacing: 10) {
            if life.rentNotice > 0 {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "envelope.open.fill")
                        .foregroundStyle(Parla.turn)
                    Text("Rent day. The landlord took \(Money.label(life.rentNotice)).")
                        .font(Parla.uiBold(14))
                        .foregroundStyle(Parla.ink)
                    Spacer()
                    Button("OK") { withAnimation { settings.clearRentNotice() } }
                        .font(Parla.uiBold(15))
                        .foregroundStyle(Parla.accent)
                        .buttonStyle(QuietButton())
                }
                Divider().overlay(Parla.line)
            }
            if rent == 0 {
                Label("No rent. This place is yours.", systemImage: "key.fill")
                    .font(Parla.uiBold(15))
                    .foregroundStyle(Parla.ink)
            } else if settings.currentTopic == nil && !life.behindOnRent {
                Label("Rent is paused. Every chapter is done, so review shifts go straight to savings.", systemImage: "pause.circle.fill")
                    .font(Parla.uiBold(15))
                    .foregroundStyle(Parla.ink)
                    .fixedSize(horizontal: false, vertical: true)
            } else if life.behindOnRent {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(Parla.danger)
                    Text("You’re \(SettingsStore.euros(-life.money)) behind on rent")
                        .font(Parla.uiBold(16))
                        .foregroundStyle(Parla.ink)
                }
                Text("The lights are off until it’s paid. Your next pay goes to the landlord first.")
                    .font(Parla.ui(13))
                    .foregroundStyle(Parla.muted)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                let covered = life.money >= rent
                HStack {
                    Label("Rent \(Money.label(rent))", systemImage: "house.fill")
                        .font(Parla.uiBold(16))
                        .foregroundStyle(Parla.ink)
                    Spacer()
                    Text(covered ? "Covered" : dueLabel)
                        .font(Parla.uiBold(15))
                        .foregroundStyle(covered ? Parla.success : Parla.turn)
                }
                ProgressView(value: Double(min(max(life.money, 0), rent)), total: Double(rent))
                    .tint(covered ? Parla.success : Parla.turn)
                if !covered {
                    Text("\(Money.label(rent - max(life.money, 0))) to go")
                        .font(Parla.ui(15))
                        .foregroundStyle(Parla.muted)
                }
            }
        }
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
        let affordable = !life.behindOnRent && life.money >= item.cost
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

                requirement(done: life.fixedUp, text: "Fix up this place (\(life.fixedCount) of \(life.fixItems.count))")
                requirement(done: life.money >= next.cost, text: "Save the \(Money.label(next.cost)) deposit")
                if next.rent > 0 {
                    Text("Rent there is \(Money.label(next.rent)) a week.")
                        .font(Parla.ui(13))
                        .foregroundStyle(Parla.muted)
                } else {
                    Text("No more rent, ever. This is the goal.")
                        .font(Parla.ui(13))
                        .foregroundStyle(Parla.muted)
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
                        Text("\(chapter.title). Pays \(Money.label(RewardCalculator.basePay(chapterIndex: index))) or more.")
                            .font(Parla.ui(14))
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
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
            .background(Parla.accent, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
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
                        Text("\(info.placesDone) \(info.placesDone == 1 ? "place" : "places") done")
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
