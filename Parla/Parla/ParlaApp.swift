import SwiftUI
import UIKit

@main
struct ParlaApp: App {
    init() {
        let canvas = UIColor(Parla.canvas)
        let accent = UIColor(Parla.accent)
        let ink = UIColor(Parla.ink)

        let navFont = UIFont.systemFont(ofSize: 17, weight: .semibold)
        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor = canvas
        nav.shadowColor = .clear
        nav.titleTextAttributes = [.font: navFont, .foregroundColor: ink]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().tintColor = accent
    }

    @StateObject private var settings = SettingsStore()
    @StateObject private var phrasebook = PhrasebookStore()
    @StateObject private var conversation = ConversationController()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(settings)
                .environmentObject(phrasebook)
                .environmentObject(conversation)
                .tint(Parla.accent)
                .preferredColorScheme(.light)
                .onChange(of: scenePhase) { _, phase in
                    if phase != .active { settings.flushProgress() }
                }
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var phrasebook: PhrasebookStore
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var conversation: ConversationController

    private var debugScreen: String? {
        #if DEBUG
        return ProcessInfo.processInfo.environment["PARLA_OPEN"]
        #else
        return nil
        #endif
    }

    @ViewBuilder private var debugStage: some View {
        #if DEBUG
        StagePreview()
        #endif
    }

    var body: some View {
        Group {
            // Order: language and story, the opening story, your details, the look builder, your level, then learning.
            if settings.erased {
                EraseDoneView()
            } else if debugScreen == "stage" {
                debugStage
            } else if debugScreen == "looks" {
                LookPickerView(onboarding: true)
            } else if debugScreen == "journeyview" {
                NavigationStack { PathOverviewView(compact: true) }
            } else if debugScreen == "shopview" {
                NavigationStack { HomeView() }
            } else if debugScreen == "languages" {
                LanguageSwitcher()
            } else if debugScreen == "placement" {
                PlacementView()
            } else if !settings.hasSeenWelcome {
                WelcomeView()
            } else if !settings.hasSeenBackstory {
                BackstoryView()
            } else if settings.needsPlayerDetails {
                // Lessons say your name, age and hometown out loud, so they're asked before the look and the lessons.
                PlayerDetailsView()
            } else if !settings.hasBuiltLook {
                LookPickerView(onboarding: true)
            } else if settings.life.backstory == nil {
                // A language picked later from the switcher is a new town with its own opening.
                TownArrivalView()
            } else if settings.needsPlacement {
                // Once per language, including a language picked later from the switcher.
                PlacementView()
            } else {
                ImmersiveRootView()
            }
        }
        .task {
            conversation.bind(settings)
            if settings.hasSeenWelcome { VoiceLibrary.shared.prepare(settings.language) }
            catchUpReview()
        }
        .onChange(of: settings.language) { _, language in
            conversation.bind(settings)
            if settings.hasSeenWelcome { VoiceLibrary.shared.prepare(language) }
            catchUpReview()
        }
    }

    /// Lines from lessons passed before review existed join the deck, a few a day.
    private func catchUpReview() {
        let language = settings.language
        let passed = SpeakPath.topics(for: language).filter { settings.passedScenes.contains($0.id) && !FamilyTopics.isDinner($0) }
        phrasebook.catchUp(topics: passed, language: language)
    }
}

/// Your place is the main screen. Work (the lesson) opens over it, and the pay comes back to it.
struct ImmersiveRootView: View {
    @EnvironmentObject private var phrasebook: PhrasebookStore
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var conversation: ConversationController
    @Environment(\.scenePhase) private var scenePhase
    @State private var showMenu = false
    @State private var menuStart: [MenuDestination] = []
    @State private var working = false
    @State private var moneyBefore = 0
    @State private var homecoming: Int?

    var body: some View {
        NavigationStack {
            PlaceView(homecoming: $homecoming, onWork: goToWork, onMenu: { showMenu = true })
        }
        .onAppear {
            #if DEBUG
            if let open = ProcessInfo.processInfo.environment["PARLA_OPEN"] {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { debugOpen(open) }
            }
            #endif
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            settings.refreshStreakIfBroken()
            // Mid-shift, rent waits for the trip home, so the pay shown on arrival is the pay earned.
            if !working { settings.settleRent() }
        }
        .onChange(of: settings.language) { _, _ in
            settings.settleRent()
        }
        .sheet(isPresented: $showMenu, onDismiss: { menuStart = [] }) {
            MenuSheet(start: menuStart) { showMenu = false }
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .fullScreenCover(isPresented: $working, onDismiss: cameHome) {
            WorkView { working = false }
                .environmentObject(settings)
                .environmentObject(phrasebook)
                .environmentObject(conversation)
        }
    }

    #if DEBUG
    private func debugOpen(_ open: String) {
        let pages: [String: MenuDestination] = ["talk": .talk, "me": .me, "settings": .settings, "journey": .journey, "shop": .place]
        if open == "work" { goToWork(); return }
        if open == "review" {
            phrasebook.catchUp(topics: Array(SpeakPath.topics(for: settings.language).prefix(2)), language: settings.language)
            return
        }
        if open == "menu" { showMenu = true; return }
        guard let page = pages[open] else { return }
        menuStart = [page]
        DispatchQueue.main.async { showMenu = true }
    }
    #endif

    private func goToWork() {
        settings.settleRent()
        moneyBefore = settings.life.money
        working = true
    }

    private func cameHome() {
        homecoming = settings.life.money - moneyBefore
    }
}

/// A shift: the lesson, full screen, with one way back home.
struct WorkView: View {
    @EnvironmentObject private var settings: SettingsStore
    var onHome: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            PracticeHomeView(onShiftDone: onHome)
                .environment(\.tabIndex, 0)
                .ignoresSafeArea()

            Button(action: onHome) {
                HStack(spacing: 6) {
                    Text(settings.moneyLabel)
                    Image(systemName: "house.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .accessibilityHidden(true)
                }
                .font(Parla.uiBold(15))
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background {
                    ZStack {
                        Capsule().fill(.ultraThinMaterial)
                        Capsule().fill(Color.black.opacity(0.32))
                    }
                }
                .shadow(color: .black.opacity(0.2), radius: 3, y: 1)
            }
            .accessibilityLabel("Back home, \(settings.moneyLabel)")
            .buttonStyle(.plain)
            .padding(.top, 12)
            .padding(.trailing, 16)
        }
    }
}

private struct TabIndexKey: EnvironmentKey {
    static let defaultValue = 0
}

/// True while a sheet covers Speak, so the drill stops talking and listening underneath it.
private struct SpeakCoveredKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var tabIndex: Int {
        get { self[TabIndexKey.self] }
        set { self[TabIndexKey.self] = newValue }
    }

    var speakCovered: Bool {
        get { self[SpeakCoveredKey.self] }
        set { self[SpeakCoveredKey.self] = newValue }
    }
}
