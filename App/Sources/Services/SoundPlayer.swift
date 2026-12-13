import AVFoundation

/// Plays short sound effects bundled with the app.
///
/// Placeholder: no audio files ship yet, so every `play` is silently a no-op.
/// TODO(audio): add original `.caf` files named after `FeedbackEvent` cases
/// (e.g. `scoop.caf`, `win.caf`) to App/Resources/Sounds. Do not use sounds from other games.
@MainActor
final class SoundPlayer {
    static let shared = SoundPlayer()

    private var players: [FeedbackEvent: AVAudioPlayer] = [:]
    private var didConfigureSession = false

    func play(_ event: FeedbackEvent) {
        configureSessionIfNeeded()
        if let player = players[event] ?? makePlayer(for: event) {
            player.currentTime = 0
            player.play()
        }
    }

    private func makePlayer(for event: FeedbackEvent) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: event.soundFileName, withExtension: "caf"),
              let player = try? AVAudioPlayer(contentsOf: url)
        else { return nil }
        player.prepareToPlay()
        players[event] = player
        return player
    }

    private func configureSessionIfNeeded() {
        guard !didConfigureSession else { return }
        didConfigureSession = true
        #if os(iOS)
        // `.ambient` mixes with the user's music and respects the silent switch.
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        #endif
    }
}

private extension FeedbackEvent {
    var soundFileName: String {
        switch self {
        case .scoop: "scoop"
        case .bigScoop: "big-scoop"
        case .mark: "mark"
        case .unmark: "unmark"
        case .win: "win"
        case .lose: "lose"
        }
    }
}
