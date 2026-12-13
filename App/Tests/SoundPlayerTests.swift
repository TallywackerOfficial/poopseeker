@testable import Poopsweeper
import XCTest

@MainActor
final class SoundPlayerTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suiteName: String!

    override func setUp() async throws {
        suiteName = "SoundPlayerTests-\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
    }

    func testEveryEffectShipsInTheAppBundle() {
        for effect in SoundEffect.allCases {
            XCTAssertNotNil(
                Bundle.main.url(forResource: effect.rawValue, withExtension: SoundEffect.fileExtension),
                "missing \(effect.rawValue).\(SoundEffect.fileExtension)"
            )
        }
    }

    func testPreloadDecodesEveryEffect() {
        let player = SoundPlayer(settings: AppSettings(defaults: defaults))
        player.preload()
        XCTAssertEqual(player.loadedEffects, Set(SoundEffect.allCases))
    }

    func testRespectsTheSoundSetting() {
        let settings = AppSettings(defaults: defaults)
        settings.soundEnabled = false
        let player = SoundPlayer(settings: settings)
        player.preload()
        for effect in SoundEffect.allCases {
            XCTAssertFalse(player.play(effect), "\(effect) played while sound is off")
        }
    }

    func testEveryFeedbackEventHasItsOwnSound() {
        let events: [FeedbackEvent] = [.scoop, .bigScoop, .mark, .unmark, .win, .lose]
        XCTAssertEqual(Set(events.map(\.soundEffect)).count, events.count)
        XCTAssertEqual(FeedbackEvent.bigScoop.soundEffect, .cascade)
    }

    func testAStubCanStandInForTheRealPlayer() {
        let stub = RecordingSoundPlayer()
        let player: any SoundPlaying = stub
        player.play(.scoop)
        player.play(.win)
        XCTAssertEqual(stub.played, [.scoop, .win])
    }
}

@MainActor
private final class RecordingSoundPlayer: SoundPlaying {
    private(set) var played: [SoundEffect] = []
    func preload() {}
    @discardableResult
    func play(_ effect: SoundEffect) -> Bool {
        played.append(effect)
        return true
    }
}
