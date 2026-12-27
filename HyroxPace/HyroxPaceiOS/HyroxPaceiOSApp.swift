import SwiftUI

@main
struct HyroxPaceiOSApp: App {
    @StateObject private var store = PlanStore()

    var body: some Scene {
        WindowGroup {
            Group {
                if store.plan != nil {
                    PlanView()
                } else {
                    SetupView(steps: SetupStep.allCases)
                }
            }
            .environmentObject(store)
            .foregroundStyle(.white)
            .background(Color.black.ignoresSafeArea())
            .preferredColorScheme(.dark)
            .tint(RaceStyle.first)
            .onAppear { store.start() }
        }
    }
}
