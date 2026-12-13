import PoopsweeperCore
import SwiftUI

enum Route: Hashable {
    case game(Difficulty)
    case settings
}

struct MainMenuView: View {
    @State private var path: [Route] = []
    @State private var showingCustomBox = false

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 28) {
                    header
                    VStack(spacing: 12) {
                        ForEach(Difficulty.presets) { difficulty in
                            NavigationLink(value: Route.game(difficulty)) {
                                DifficultyRow(difficulty: difficulty)
                            }
                        }
                        Button {
                            showingCustomBox = true
                        } label: {
                            MenuRow(icon: "slider.horizontal.3", title: "Custom Box", subtitle: "Pick your own size")
                        }
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: 480)
                }
                .padding()
                .frame(maxWidth: .infinity)
            }
            .background(Theme.tray.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    NavigationLink(value: Route.settings) {
                        Label("Settings", systemImage: "gearshape")
                    }
                }
            }
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .game(let difficulty): GameView(difficulty: difficulty)
                case .settings: SettingsView()
                }
            }
            .sheet(isPresented: $showingCustomBox) {
                CustomBoxView { configuration in
                    showingCustomBox = false
                    path.append(.game(.custom(configuration)))
                }
            }
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Text("💩")
                .font(.system(size: 72))
                .accessibilityHidden(true)
            Text("Poopsweeper")
                .font(.largeTitle.weight(.heavy))
                .fontDesign(.rounded)
            Text("Scoop the litter. Dodge the surprises.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 24)
    }
}

private struct DifficultyRow: View {
    let difficulty: Difficulty

    var body: some View {
        let c = difficulty.configuration
        MenuRow(
            icon: icon,
            title: difficulty.displayName,
            subtitle: "\(c.columns) × \(c.rows) box · \(c.poopCount) poops"
        )
    }

    private var icon: String {
        switch difficulty {
        case .kitten: "cat"
        case .cat: "cat.fill"
        case .bigCat: "pawprint.fill"
        case .custom: "slider.horizontal.3"
        }
    }
}

private struct MenuRow: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .frame(width: 44, height: 44)
                .background(Theme.litter, in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundStyle(.tertiary)
        }
        .padding()
        .background(.background, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Theme.trayBorder))
        .contentShape(Rectangle())
    }
}

#if DEBUG
#Preview {
    MainMenuView()
        .environment(AppSettings())
        .environment(StoreService())
}
#endif
