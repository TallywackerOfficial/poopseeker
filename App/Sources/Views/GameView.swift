import PoopsweeperCore
import SwiftUI

@MainActor
struct GameView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dismiss) private var dismiss
    @State private var model: GameViewModel

    init(difficulty: Difficulty) {
        _model = State(initialValue: GameViewModel(difficulty: difficulty))
    }

    var body: some View {
        VStack(spacing: 0) {
            TopBarView(model: model)
            BoardView(model: model)
        }
        .background(Theme.background.ignoresSafeArea())
        .overlay {
            if model.game.isFinished {
                GameOverOverlay(
                    didWin: model.game.status == .won,
                    elapsed: model.game.elapsed(at: .now),
                    onPlayAgain: { withAnimation { model.newGame() } },
                    onMenu: { dismiss() }
                )
                .transition(.scale(scale: 0.9).combined(with: .opacity))
            }
        }
        .animation(.spring(duration: 0.35), value: model.game.isFinished)
        .navigationTitle(model.difficulty.displayName)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .sensoryFeedback(trigger: model.feedback) { _, trigger in
            guard settings.hapticsEnabled, let trigger else { return nil }
            return trigger.event.sensoryFeedback
        }
        .onChange(of: model.feedback) { _, trigger in
            guard settings.soundEnabled, let trigger else { return }
            SoundPlayer.shared.play(trigger.event)
        }
        .onAppear { model.allowsQuestionMarks = settings.questionMarksEnabled }
        .onChange(of: settings.questionMarksEnabled) { _, enabled in model.allowsQuestionMarks = enabled }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { model.resume() } else { model.pause() }
        }
        .onDisappear { model.pause() }
    }
}
