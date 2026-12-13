import SwiftUI

@main
@MainActor
struct PoopsweeperApp: App {
    @State private var settings = AppSettings()
    @State private var store = StoreService()

    var body: some Scene {
        WindowGroup {
            MainMenuView()
                .environment(settings)
                .environment(store)
                .tint(Theme.accent)
                .task { await store.start() }
        }
    }
}
