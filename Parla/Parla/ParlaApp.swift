import SwiftUI
import UIKit

@main
struct ParlaApp: App {
    init() {
        #if DEBUG
        DebugLaunch.apply()
        #endif
        let canvas = UIColor(Parla.canvas)
        let accent = UIColor(Parla.accent)
        let ink = UIColor(Parla.ink)

        let navFont = UIFontMetrics(forTextStyle: .headline).scaledFont(for: UIFont(name: Parla.Face.display.rawValue, size: 19) ?? .systemFont(ofSize: 17, weight: .semibold), maximumPointSize: 24)
        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor = canvas
        nav.shadowColor = .clear
        nav.titleTextAttributes = [.font: navFont, .foregroundColor: ink]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        if let bar = UIFont(name: Parla.Face.medium.rawValue, size: 16) {
            let item = UIBarButtonItemAppearance()
            item.normal.titleTextAttributes = [.font: UIFontMetrics(forTextStyle: .body).scaledFont(for: bar, maximumPointSize: 20)]
            nav.buttonAppearance = item
            nav.doneButtonAppearance = item
        }
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().tintColor = accent
    }

    var body: some Scene {
        WindowGroup {
            AppSession()
        }
    }
}

/// Holds the stores for one run of the app. After "Erase all my data" a fresh set replaces them.
private struct AppSession: View {
    @State private var generation = 0

    var body: some View {
        SessionStores(onRestart: { generation += 1 })
            .id(generation)
    }
}

private struct SessionStores: View {
    var onRestart: () -> Void
    @StateObject private var settings = SettingsStore()
    @StateObject private var phrasebook = PhrasebookStore()
    @StateObject private var conversation = ConversationController()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        RootView(onRestart: onRestart)
            .environmentObject(settings)
            .environmentObject(phrasebook)
            .environmentObject(conversation)
            .font(Parla.ui(16))
            .tint(Parla.accent)
            .preferredColorScheme(.light)
            .onChange(of: scenePhase) { _, phase in
                if phase != .active { settings.flushProgress() }
            }
            .onChange(of: settings.erased) { _, erased in
                guard erased else { return }
                conversation.discardSession()
                phrasebook.stopSaving()
            }
    }
}

struct RootView: View {
    var onRestart: () -> Void = {}
    @EnvironmentObject private var phrasebook: PhrasebookStore
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var conversation: ConversationController
    /// Holds setup on screen until its last step, even after the first language is placed.
    @State private var settingUp = false

    #if DEBUG
    private var debugScreen: String? { ProcessInfo.processInfo.environment["PARLA_OPEN"] }

    private static let debugStages: Set<String> = ["stage", "looks", "journeyview", "shopview", "roomview", "languages", "placement", "reviewview", "legal"]

    @ViewBuilder private func debugStage(_ screen: String) -> some View {
        switch screen {
        case "stage": StagePreview()
        case "looks": LookPickerView(onboarding: true)
        case "journeyview": NavigationStack { PathOverviewView(compact: true) }
        case "shopview": NavigationStack { HomeView() }
        case "roomview": NavigationStack { RoomView() }
        case "languages": LanguageSwitcher()
        case "legal": NavigationStack { LegalIndexView() }
        case "reviewview": ReviewView(onDone: { _ in })
        default: PlacementView()
        }
    }
    #endif

    var body: some View {
        Group {
            if settings.erased {
                EraseDoneView(onRestart: onRestart)
            } else {
                content
            }
        }
        .task {
            conversation.bind(settings)
            if !settings.needsOnboarding { VoiceLibrary.shared.prepare(settings.language) }
            catchUpReview()
        }
        .onChange(of: settings.language) { _, language in
            conversation.bind(settings)
            if !settingUp, !settings.needsOnboarding { VoiceLibrary.shared.prepare(language) }
            catchUpReview()
        }
    }

    @ViewBuilder private var content: some View {
        #if DEBUG
        if let debugScreen, Self.debugStages.contains(debugScreen) {
            debugStage(debugScreen)
        } else {
            flow
        }
        #else
        flow
        #endif
    }

    @ViewBuilder private var flow: some View {
        if settingUp || settings.needsOnboarding {
            WelcomeView(onFinish: { settingUp = false })
                .onAppear { settingUp = true }
        } else if settings.needsPlacement {
            // Once per language added later from the switcher.
            PlacementView()
                .id(settings.language)
        } else {
            ImmersiveRootView()
        }
    }

    /// Lines from lessons passed before review existed join the deck, a few a day.
    private func catchUpReview() {
        let language = settings.language
        let passed = SpeakPath.topics(for: language).filter { settings.passedScenes.contains($0.id) && !FamilyTopics.isDinner($0) }
        phrasebook.catchUp(topics: passed, language: language)
    }
}

/// The next conversation is the main screen. It opens full screen, and what it earned comes back for your room.
struct ImmersiveRootView: View {
    @EnvironmentObject private var phrasebook: PhrasebookStore
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var conversation: ConversationController
    @Environment(\.scenePhase) private var scenePhase
    @State private var showMenu = false
    @State private var menuStart: [MenuDestination] = []
    @State private var talking = false
    @State private var moneyBefore = 0
    @State private var homecoming: Int?

    var body: some View {
        NavigationStack {
            PlaceView(homecoming: $homecoming, onTalk: startTalk, onMenu: { showMenu = true })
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
        }
        .sheet(isPresented: $showMenu, onDismiss: { menuStart = [] }) { [menuStart] in
            MenuSheet(start: menuStart) { showMenu = false }
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .fullScreenCover(isPresented: $talking, onDismiss: cameHome) {
            TalkView { talking = false }
                .environmentObject(settings)
                .environmentObject(phrasebook)
                .environmentObject(conversation)
        }
    }

    #if DEBUG
    private func debugOpen(_ open: String) {
        let pages: [String: MenuDestination] = ["talk": .talk, "me": .me, "settings": .settings, "journey": .journey, "shop": .place]
        if open == "work" { startTalk(); return }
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

    private func startTalk() {
        moneyBefore = settings.life.money
        talking = true
    }

    private func cameHome() {
        homecoming = settings.life.money - moneyBefore
    }
}

/// A lesson, full screen, with one way back home.
struct TalkView: View {
    var onHome: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            PracticeHomeView(onTalkDone: onHome)
                .environment(\.tabIndex, 0)

            Button(action: onHome) { RoundIcon(symbol: "house.fill") }
                .accessibilityLabel("Back home")
                .buttonStyle(.plain)
                .padding(.top, 8)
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
