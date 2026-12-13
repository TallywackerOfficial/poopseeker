import PoopsweeperCore
import SwiftUI

/// Something the player should *feel* or *hear*. Derived from a `MoveOutcome`.
enum FeedbackEvent: Hashable {
    case scoop
    case bigScoop
    case mark
    case unmark
    case win
    case lose

    init?(_ outcome: MoveOutcome) {
        switch outcome {
        case .ignored: return nil
        case .scooped(let tiles): self = tiles.count > 1 ? .bigScoop : .scoop
        case .marked(_, let mark): self = mark == .none ? .unmark : .mark
        case .won: self = .win
        case .lost: self = .lose
        }
    }

    /// SwiftUI's iOS 17 haptics API; respects the system "System Haptics" setting.
    var sensoryFeedback: SensoryFeedback {
        switch self {
        case .scoop: .selection
        case .bigScoop: .impact(weight: .light)
        case .mark: .impact(weight: .medium)
        case .unmark: .impact(weight: .light, intensity: 0.5)
        case .win: .success
        case .lose: .error
        }
    }
}

/// Wraps an event with a unique id so repeating the same event still changes the trigger value.
struct FeedbackTrigger: Equatable {
    let id: Int
    let event: FeedbackEvent
}
