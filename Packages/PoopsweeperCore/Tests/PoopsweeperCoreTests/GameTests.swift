import XCTest
@testable import PoopsweeperCore

final class GameTests: XCTestCase {
    // MARK: First scoop

    func testFirstScoopIsAlwaysSafeAndOpensAnArea() {
        for seed in UInt64(0)..<200 {
            for difficulty in Difficulty.presets {
                var game = Game(difficulty: difficulty, seed: seed)
                let first = c(seed.isMultiple(of: 2) ? 0 : 7, Int(seed % 9))
                let outcome = game.scoop(first, at: t0)
                XCTAssertNotEqual(outcome, .lost(trigger: first), "seed \(seed) \(difficulty)")
                XCTAssertEqual(game.board[first].adjacentPoops, 0, "first scoop is a zero tile")
                XCTAssertTrue(game.board.neighbors(of: first).allSatisfy { game.board[$0].isScooped })
                XCTAssertEqual(game.board.tiles.filter(\.hasPoop).count, difficulty.configuration.poopCount)
            }
        }
    }

    func testSameSeedAndFirstScoopReproduceTheSameBox() {
        var a = Game(difficulty: .cat, seed: 77)
        var b = Game(difficulty: .cat, seed: 77)
        a.scoop(c(8, 8), at: t0)
        b.scoop(c(8, 8), at: t0)
        XCTAssertEqual(a.board, b.board)
    }

    func testPoopsArePlacedLazily() {
        var game = Game(difficulty: .kitten, seed: 1)
        XCTAssertFalse(game.board.poopsPlaced)
        XCTAssertEqual(game.status, .ready)
        game.toggleMark(c(0, 0))
        XCTAssertFalse(game.board.poopsPlaced, "marking doesn't start the game")
        XCTAssertEqual(game.status, .ready)
        game.scoop(c(4, 4), at: t0)
        XCTAssertTrue(game.board.poopsPlaced)
        XCTAssertEqual(game.status, .playing)
    }

    // MARK: Scoop / win / lose

    func testScoopingAPoopLoses() throws {
        var game = try makeGame(["*....", ".....", ".....", ".....", "....."])
        XCTAssertEqual(game.scoop(c(0, 0), at: t0), .lost(trigger: c(0, 0)))
        XCTAssertEqual(game.status, .lost(trigger: c(0, 0)))
        XCTAssertTrue(game.isFinished)
        XCTAssertFalse(game.clock.isRunning)
    }

    func testScoopingAllCleanTilesWins() throws {
        var game = try makeGame([
            "*....",
            ".....",
            ".....",
            ".....",
            "....*",
        ])
        // (2,2) is a zero tile; the flood reaches every clean tile, so a single scoop wins.
        let outcome = game.scoop(c(2, 2), at: t0)
        guard case .won(let scooped) = outcome else { return XCTFail("expected win, got \(outcome)") }
        XCTAssertEqual(scooped.count, 23)
        XCTAssertEqual(game.status, .won)
        XCTAssertEqual(game.board.scoopedCount, game.configuration.cleanTileCount)
    }

    func testWinOnLastTileAutoFlagsPoopsAndStopsClock() throws {
        var game = try makeGame([
            "*.*..",
            ".....",
            ".....",
            ".....",
            ".....",
        ])
        let first = game.scoop(c(4, 4), at: t0)
        guard case .scooped = first else { return XCTFail("expected scooped, got \(first)") }
        XCTAssertFalse(game.board[c(0, 1)].isScooped, "(0,1) is enclosed by poops and numbers")
        let last = game.scoop(c(0, 1), at: t0.addingTimeInterval(12))
        XCTAssertEqual(last, .won(scooped: [c(0, 1)]))
        XCTAssertEqual(game.status, .won)
        XCTAssertEqual(game.poopsRemaining, 0)
        XCTAssertEqual(game.board[c(0, 0)].mark, .flag)
        XCTAssertEqual(game.board[c(0, 2)].mark, .flag)
        XCTAssertEqual(game.elapsed(at: t0.addingTimeInterval(1_000)), 12)
    }

    func testCannotScoopFlaggedTileButCanScoopQuestionMark() throws {
        var game = try makeGame(["*....", ".....", ".....", ".....", "....*"], allowsQuestionMarks: true)
        game.scoop(c(1, 1), at: t0) // start the game (a "1", so no cascade)
        game.toggleMark(c(0, 0))
        XCTAssertEqual(game.scoop(c(0, 0), at: t0), .ignored)
        game.toggleMark(c(0, 0)) // → question
        XCTAssertEqual(game.board[c(0, 0)].mark, .question)
        XCTAssertEqual(game.scoop(c(0, 0), at: t0), .lost(trigger: c(0, 0)))
    }

    func testScoopingAlreadyScoopedOrOutOfBoundsIsIgnored() throws {
        var game = try makeGame(["*....", ".....", ".....", ".....", "....*"])
        game.scoop(c(1, 1), at: t0)
        XCTAssertEqual(game.scoop(c(1, 1), at: t0), .ignored)
        XCTAssertEqual(game.scoop(c(-1, 0), at: t0), .ignored)
        XCTAssertEqual(game.scoop(c(0, 99), at: t0), .ignored)
    }

    func testNoMovesAfterGameEnds() throws {
        var game = try makeGame(["*....", ".....", ".....", ".....", "....*"])
        game.scoop(c(0, 0), at: t0)
        let snapshot = game
        XCTAssertEqual(game.scoop(c(2, 2), at: t0), .ignored)
        XCTAssertEqual(game.toggleMark(c(4, 4)), .ignored)
        XCTAssertEqual(game.chord(c(1, 1), at: t0), .ignored)
        XCTAssertEqual(game, snapshot)
    }

    // MARK: Marks

    func testMarkCyclingWithoutQuestionMarks() {
        var game = Game(difficulty: .kitten, seed: 1)
        XCTAssertEqual(game.toggleMark(c(0, 0)), .marked(c(0, 0), .flag))
        XCTAssertEqual(game.poopsRemaining, 9)
        XCTAssertEqual(game.toggleMark(c(0, 0)), .marked(c(0, 0), .none))
        XCTAssertEqual(game.poopsRemaining, 10)
    }

    func testMarkCyclingWithQuestionMarks() {
        var game = Game(difficulty: .kitten, seed: 1, allowsQuestionMarks: true)
        XCTAssertEqual(game.toggleMark(c(0, 0)), .marked(c(0, 0), .flag))
        XCTAssertEqual(game.toggleMark(c(0, 0)), .marked(c(0, 0), .question))
        XCTAssertEqual(game.poopsRemaining, 10, "question marks don't count as flags")
        XCTAssertEqual(game.toggleMark(c(0, 0)), .marked(c(0, 0), .none))
    }

    func testCannotMarkScoopedTile() {
        var game = Game(difficulty: .kitten, seed: 1)
        game.scoop(c(4, 4), at: t0)
        XCTAssertEqual(game.toggleMark(c(4, 4)), .ignored)
    }

    func testPoopsRemainingCanGoNegative() {
        var game = Game(difficulty: .custom(BoardConfiguration(unchecked: 5, columns: 5, poopCount: 1)), seed: 1)
        game.toggleMark(c(0, 0))
        game.toggleMark(c(0, 1))
        XCTAssertEqual(game.poopsRemaining, -1)
    }

    // MARK: Chording

    private func chordFixture() throws -> Game {
        // (4,4) is walled in by poops and numbers, so chording can't cascade into a win.
        var game = try makeGame([
            "*....",
            ".....",
            ".....",
            "....*",
            "...*.",
        ])
        // Scoop (1,1) without flooding: it is a "1" (touches the poop at (0,0)).
        game.scoop(c(1, 1), at: t0)
        return game
    }

    func testChordIgnoredWhenFlagCountDoesNotMatch() throws {
        var game = try chordFixture()
        XCTAssertEqual(game.chord(c(1, 1), at: t0), .ignored)
    }

    func testChordScoopsUnflaggedNeighbors() throws {
        var game = try chordFixture()
        game.toggleMark(c(0, 0))
        let outcome = game.chord(c(1, 1), at: t0)
        guard case .scooped(let scooped) = outcome else { return XCTFail("got \(outcome)") }
        XCTAssertFalse(scooped.contains(c(0, 0)))
        XCTAssertTrue(game.board.neighbors(of: c(1, 1)).allSatisfy {
            game.board[$0].isScooped || game.board[$0].mark == .flag
        })
        // (2,2) is a zero tile, so the flood continues beyond the immediate neighbors.
        XCTAssertGreaterThan(scooped.count, 7)
        XCTAssertFalse(game.board[c(4, 4)].isScooped)
        XCTAssertEqual(game.status, .playing)
    }

    func testChordWithWrongFlagLoses() throws {
        var game = try chordFixture()
        game.toggleMark(c(0, 1)) // wrong guess
        XCTAssertEqual(game.chord(c(1, 1), at: t0), .lost(trigger: c(0, 0)))
        XCTAssertEqual(game.appearance(at: c(0, 1)), .wrongFlag)
        XCTAssertEqual(game.appearance(at: c(0, 0)), .poop(isTrigger: true))
    }

    func testChordOnCoveredOrZeroTileIsIgnored() throws {
        var game = try makeGame(["*....", ".....", ".....", ".....", "....*"])
        XCTAssertEqual(game.chord(c(2, 2), at: t0), .ignored, "not playing yet")
        game.scoop(c(1, 1), at: t0)
        XCTAssertEqual(game.chord(c(3, 3), at: t0), .ignored, "covered tile")
    }

    func testScoopOrChordDispatches() throws {
        var game = try chordFixture()
        game.toggleMark(c(0, 0))
        guard case .scooped = game.scoopOrChord(c(1, 1), at: t0) else { return XCTFail() }
    }

    // MARK: Appearance

    func testAppearance() throws {
        var game = try makeGame(["*....", ".....", ".....", ".....", "....*"])
        XCTAssertEqual(game.appearance(at: c(0, 0)), .covered(.none))
        game.toggleMark(c(4, 4))
        XCTAssertEqual(game.appearance(at: c(4, 4)), .covered(.flag))
        game.scoop(c(1, 1), at: t0)
        XCTAssertEqual(game.appearance(at: c(1, 1)), .clean(adjacentPoops: 1))
        game.scoop(c(0, 0), at: t0)
        XCTAssertEqual(game.appearance(at: c(0, 0)), .poop(isTrigger: true))
        XCTAssertEqual(game.appearance(at: c(4, 4)), .covered(.flag), "correct flags stay flags after a loss")
    }

    func testUnflaggedPoopsRevealedOnLoss() throws {
        var game = try makeGame(["*....", ".....", ".....", ".....", "....*"])
        game.scoop(c(0, 0), at: t0)
        XCTAssertEqual(game.appearance(at: c(4, 4)), .poop(isTrigger: false))
    }

    // MARK: Clock & persistence

    func testClockStartsOnFirstScoopAndPausesOnlyWhilePlaying() {
        var game = Game(difficulty: .kitten, seed: 3)
        game.pause(at: t0)
        XCTAssertEqual(game.clock.state, .idle)
        game.scoop(c(4, 4), at: t0)
        XCTAssertTrue(game.clock.isRunning)
        game.pause(at: t0.addingTimeInterval(4))
        XCTAssertEqual(game.elapsed(at: t0.addingTimeInterval(60)), 4)
        game.resume(at: t0.addingTimeInterval(60))
        XCTAssertEqual(game.elapsed(at: t0.addingTimeInterval(61)), 5)
    }

    func testScoopWhilePausedResumesClock() throws {
        var game = try makeGame(["*....", ".....", ".....", ".....", "....*"])
        game.scoop(c(1, 1), at: t0)
        game.pause(at: t0.addingTimeInterval(2))
        game.scoop(c(1, 0), at: t0.addingTimeInterval(10))
        XCTAssertTrue(game.clock.isRunning)
        XCTAssertEqual(game.elapsed(at: t0.addingTimeInterval(11)), 3)
    }

    func testCodableRoundTrip() throws {
        var game = Game(difficulty: .cat, seed: 5, allowsQuestionMarks: true)
        game.scoop(c(3, 3), at: t0)
        game.toggleMark(c(15, 15))
        let decoded = try JSONDecoder().decode(Game.self, from: JSONEncoder().encode(game))
        XCTAssertEqual(decoded, game)
    }
}
