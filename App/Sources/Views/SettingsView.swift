import SwiftUI

struct SettingsView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(StoreService.self) private var store
    @Environment(\.soundPlayer) private var sound

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section("Feedback") {
                Toggle("Haptics", systemImage: "iphone.radiowaves.left.and.right", isOn: $settings.hapticsEnabled)
                Toggle("Sound Effects", systemImage: "speaker.wave.2", isOn: $settings.soundEnabled)
            }

            Section {
                Toggle("Unsure Marks (?)", systemImage: "questionmark.square", isOn: $settings.questionMarksEnabled)
            } header: {
                Text("Gameplay")
            } footer: {
                Text("Long-press cycles: paw mark → ? → none.")
            }

            Section("How to Play") {
                Label("Tap to scoop litter. Numbers count poops in the 8 tiles around.", systemImage: "hand.tap")
                Label("Long-press to mark a suspected poop with a paw.", systemImage: "pawprint")
                Label("Tap a number whose poops are all marked to scoop its neighbors.", systemImage: "square.grid.3x3")
                Label("Scoop every clean tile to win. Your first scoop is always safe.", systemImage: "sparkles")
            }

            Section {
                // TODO(iap): replace with real products once StoreService is enabled.
                Label("Remove Ads", systemImage: "nosign")
                Label("Premium Litter Box Skins", systemImage: "paintpalette")
                Button("Restore Purchases") {
                    Task { await store.restorePurchases() }
                }
                .disabled(!StoreService.isEnabled)
            } header: {
                Text("Premium")
            } footer: {
                Text("Coming soon.")
            }

            Section("About") {
                LabeledContent("Version", value: Bundle.main.versionString)
                // TODO(release): point at the real hosted privacy policy before submission.
                Link("Privacy Policy", destination: URL(string: "https://example.com/poopsweeper/privacy")!)
            }
        }
        .navigationTitle("Settings")
        .onChange(of: settings.soundEnabled) { _, enabled in
            // A little confirmation that sound is back on (silent switch permitting).
            if enabled { sound?.play(.tap) }
        }
    }
}

private extension Bundle {
    var versionString: String {
        let version = object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
        let build = object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "—"
        return "\(version) (\(build))"
    }
}

#if DEBUG
#Preview {
    NavigationStack { SettingsView() }
        .environment(AppSettings())
        .environment(StoreService())
}
#endif
