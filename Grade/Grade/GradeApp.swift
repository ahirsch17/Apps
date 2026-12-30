import SwiftUI

@main
struct GradeApp: App {
    @State private var store = MediaStore()
    @State private var library = LookLibrary()
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            LibraryView()
                .environment(store)
                .environment(library)
                .preferredColorScheme(.dark)
                .tint(Theme.accent)
                .task {
                    if ProcessInfo.processInfo.arguments.contains("-freshLibrary") { store.removeAll() }
                    await store.restore(library: library)
                }
                .onChange(of: phase) { _, now in
                    if now != .active { store.save() }
                }
        }
    }
}
