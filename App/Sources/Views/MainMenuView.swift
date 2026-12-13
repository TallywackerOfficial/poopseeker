import PoopsweeperCore
import SwiftUI

enum Route: Hashable {
    case game(Difficulty)
    case settings
}

struct MainMenuView: View {
    @Environment(\.soundPlayer) private var sound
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
                            .simultaneousGesture(TapGesture().onEnded { sound?.play(.tap) })
                        }
                        Button {
                            sound?.play(.tap)
                            showingCustomBox = true
                        } label: {
                            MenuRow(title: "Custom Box", subtitle: "Pick your own size") {
                                Image(systemName: "slider.horizontal.3")
                                    .font(.title2)
                                    .foregroundStyle(Theme.ink)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: 480)
                }
                .padding()
                .frame(maxWidth: .infinity)
            }
            .background(Theme.background.ignoresSafeArea())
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
            LitterboxScene()
                .frame(width: 168, height: 168)
            Text("Poopsweeper")
                .font(.largeTitle.weight(.heavy))
                .fontDesign(.rounded)
                .foregroundStyle(Theme.ink)
            Text("Scoop the litter. Dodge the surprises.")
                .font(.subheadline)
                .foregroundStyle(Theme.inkSecondary)
        }
        .padding(.top, 24)
    }
}

private struct DifficultyRow: View {
    let difficulty: Difficulty

    var body: some View {
        let c = difficulty.configuration
        MenuRow(
            title: difficulty.displayName,
            subtitle: "\(c.columns) × \(c.rows) box · \(c.poopCount) poops"
        ) {
            icon
        }
    }

    @ViewBuilder
    private var icon: some View {
        switch difficulty {
        case .kitten: PawArt().padding(4)
        case .cat: PoopArt()
        case .bigCat: LitterboxScene(showsSparkles: false)
        case .custom: Image(systemName: "slider.horizontal.3").font(.title2)
        }
    }
}

private struct MenuRow<Icon: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder var icon: Icon

    var body: some View {
        HStack(spacing: 16) {
            icon
                .padding(6)
                .frame(width: 52, height: 52)
                .background(Theme.litter, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline).fontDesign(.rounded).foregroundStyle(Theme.ink)
                Text(subtitle).font(.subheadline).foregroundStyle(Theme.inkSecondary)
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundStyle(Theme.inkSecondary)
        }
        .padding(14)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Theme.cardBorder, lineWidth: 1.5))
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
