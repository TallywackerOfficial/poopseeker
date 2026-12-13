import SwiftUI

@main
@MainActor
struct PoopsweeperApp: App {
    @State private var settings: AppSettings
    @State private var store = StoreService()
    @State private var sound: SoundPlayer

    init() {
        let settings = AppSettings()
        _settings = State(initialValue: settings)
        _sound = State(initialValue: SoundPlayer(settings: settings))
    }

    var body: some Scene {
        WindowGroup {
            MainMenuView()
                .environment(settings)
                .environment(store)
                .environment(\.soundPlayer, sound)
                .tint(Theme.accent)
                .task { sound.preload() }
                .task { await store.start() }
        }
    }
}
