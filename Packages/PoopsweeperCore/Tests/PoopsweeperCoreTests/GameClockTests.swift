import XCTest
@testable import PoopsweeperCore

final class GameClockTests: XCTestCase {
    func testIdleClockReadsZero() {
        let clock = GameClock()
        XCTAssertEqual(clock.elapsed(at: t0.addingTimeInterval(100)), 0)
        XCTAssertFalse(clock.isRunning)
    }

    func testRunningPauseResumeStop() {
        var clock = GameClock()
        clock.start(at: t0)
        XCTAssertTrue(clock.isRunning)
        XCTAssertEqual(clock.elapsed(at: t0.addingTimeInterval(5)), 5)

        clock.pause(at: t0.addingTimeInterval(10))
        XCTAssertEqual(clock.elapsed(at: t0.addingTimeInterval(500)), 10, "paused time doesn't count")

        clock.resume(at: t0.addingTimeInterval(100))
        XCTAssertEqual(clock.elapsed(at: t0.addingTimeInterval(103)), 13)

        clock.stop(at: t0.addingTimeInterval(110))
        XCTAssertEqual(clock.state, .stopped)
        XCTAssertEqual(clock.elapsed(at: t0.addingTimeInterval(9_999)), 20)
    }

    func testInvalidTransitionsAreNoOps() {
        var clock = GameClock()
        clock.pause(at: t0)
        clock.resume(at: t0)
        XCTAssertEqual(clock.state, .idle)

        clock.start(at: t0)
        clock.start(at: t0.addingTimeInterval(50))
        XCTAssertEqual(clock.elapsed(at: t0.addingTimeInterval(60)), 60, "second start is ignored")

        clock.stop(at: t0.addingTimeInterval(60))
        clock.resume(at: t0.addingTimeInterval(70))
        clock.start(at: t0.addingTimeInterval(70))
        XCTAssertEqual(clock.state, .stopped)
    }

    func testClockNeverGoesNegative() {
        var clock = GameClock()
        clock.start(at: t0)
        XCTAssertEqual(clock.elapsed(at: t0.addingTimeInterval(-5)), 0)
    }
}
