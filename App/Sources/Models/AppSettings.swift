import Foundation
import Observation

/// User preferences, persisted in `UserDefaults`.
///
/// Note: `UserDefaults` is a "required reason" API; it is declared in `PrivacyInfo.xcprivacy` (reason CA92.1).
@MainActor
@Observable
final class AppSettings {
    private enum Key {
        static let haptics = "settings.hapticsEnabled"
        static let sound = "settings.soundEnabled"
        static let questionMarks = "settings.questionMarksEnabled"
    }

    @ObservationIgnored private let defaults: UserDefaults

    var hapticsEnabled: Bool {
        didSet { defaults.set(hapticsEnabled, forKey: Key.haptics) }
    }

    var soundEnabled: Bool {
        didSet { defaults.set(soundEnabled, forKey: Key.sound) }
    }

    /// Adds a "not sure" mark to the marking cycle.
    var questionMarksEnabled: Bool {
        didSet { defaults.set(questionMarksEnabled, forKey: Key.questionMarks) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [
            Key.haptics: true,
            Key.sound: true,
            Key.questionMarks: false,
        ])
        hapticsEnabled = defaults.bool(forKey: Key.haptics)
        soundEnabled = defaults.bool(forKey: Key.sound)
        questionMarksEnabled = defaults.bool(forKey: Key.questionMarks)
    }
}
