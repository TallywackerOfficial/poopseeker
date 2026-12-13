import Foundation
import Observation
import PoopsweeperCore

/// Owns the current `Game` and translates taps into moves.
@MainActor
@Observable
final class GameViewModel {
    enum InputMode: Hashable {
        /// Tap scoops, long-press marks.
        case scoop
        /// Tap marks, long-press scoops. Easier one-handed play on big boxes.
        case mark
    }

    private(set) var game: Game
    var inputMode: InputMode = .scoop
    /// Changes whenever a move should produce haptics or sound.
    private(set) var feedback: FeedbackTrigger?

    @ObservationIgnored private var feedbackCounter = 0

    init(difficulty: Difficulty, allowsQuestionMarks: Bool = false) {
        game = Game(difficulty: difficulty, allowsQuestionMarks: allowsQuestionMarks)
    }

    var difficulty: Difficulty { game.difficulty }

    var allowsQuestionMarks: Bool {
        get { game.allowsQuestionMarks }
        set { game.allowsQuestionMarks = newValue }
    }

    // MARK: Input

    func tap(_ coordinate: Coordinate) {
        switch inputMode {
        case .scoop: primary(coordinate)
        case .mark: secondary(coordinate)
        }
    }

    func longPress(_ coordinate: Coordinate) {
        switch inputMode {
        case .scoop: secondary(coordinate)
        case .mark: primary(coordinate)
        }
    }

    /// Scoop a covered tile, or chord a scooped number.
    func primary(_ coordinate: Coordinate) {
        apply(game.scoopOrChord(coordinate, at: .now))
    }

    func secondary(_ coordinate: Coordinate) {
        // Long-pressing a scooped number is a natural "chord" gesture too.
        if game.board[coordinate].isScooped {
            apply(game.chord(coordinate, at: .now))
        } else {
            apply(game.toggleMark(coordinate))
        }
    }

    func toggleInputMode() {
        inputMode = inputMode == .scoop ? .mark : .scoop
    }

    func newGame() {
        game = Game(difficulty: game.difficulty, allowsQuestionMarks: game.allowsQuestionMarks)
    }

    // MARK: Lifecycle

    func pause() { game.pause(at: .now) }
    func resume() { game.resume(at: .now) }

    // MARK: Private

    private func apply(_ outcome: MoveOutcome) {
        guard let event = FeedbackEvent(outcome) else { return }
        feedbackCounter += 1
        feedback = FeedbackTrigger(id: feedbackCounter, event: event)
    }
}
