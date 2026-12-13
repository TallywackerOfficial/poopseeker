import XCTest
@testable import PoopsweeperCore

final class BoardTests: XCTestCase {
    private var config: BoardConfiguration { BoardConfiguration(unchecked: 5, columns: 6, poopCount: 2) }

    func testNeighborCounts() {
        let board = Board(configuration: config)
        XCTAssertEqual(board.neighbors(of: c(0, 0)).count, 3)
        XCTAssertEqual(board.neighbors(of: c(0, 3)).count, 5)
        XCTAssertEqual(board.neighbors(of: c(4, 5)).count, 3)
        XCTAssertEqual(board.neighbors(of: c(2, 2)).count, 8)
        XCTAssertFalse(board.neighbors(of: c(2, 2)).contains(c(2, 2)))
    }

    func testContainsAndCoordinates() {
        let board = Board(configuration: config)
        XCTAssertTrue(board.contains(c(4, 5)))
        XCTAssertFalse(board.contains(c(5, 0)))
        XCTAssertFalse(board.contains(c(0, -1)))
        XCTAssertEqual(board.allCoordinates.count, 30)
        XCTAssertEqual(board.allCoordinates.first, c(0, 0))
        XCTAssertEqual(board.allCoordinates.last, c(4, 5))
    }

    func testEmptyBoardHasNoPoopsUntilPlaced() {
        let board = Board(configuration: config)
        XCTAssertFalse(board.poopsPlaced)
        XCTAssertTrue(board.tiles.allSatisfy { !$0.hasPoop && !$0.isScooped && $0.mark == .none })
    }

    func testAdjacentCounts() throws {
        let game = try makeGame([
            "*.....",
            "......",
            "..*...",
            "......",
            "......",
        ])
        let board = game.board
        XCTAssertTrue(board.poopsPlaced)
        XCTAssertEqual(board[c(0, 1)].adjacentPoops, 1)
        XCTAssertEqual(board[c(1, 1)].adjacentPoops, 2)
        XCTAssertEqual(board[c(1, 2)].adjacentPoops, 1)
        XCTAssertEqual(board[c(3, 3)].adjacentPoops, 1)
        XCTAssertEqual(board[c(4, 5)].adjacentPoops, 0)
        XCTAssertEqual(board[c(0, 0)].adjacentPoops, 0, "poops count neighbors, not themselves")
    }

    func testFloodScoopStopsAtNumbers() throws {
        var board = try makeGame([
            "......",
            "......",
            "......",
            "...***",
            "...*..",
        ]).board
        let scooped = board.floodScoop(from: c(0, 0))
        // All of rows 0–2, plus (3,0..2) and (4,0..2); never a poop.
        XCTAssertEqual(Set(scooped).count, scooped.count, "no duplicates")
        XCTAssertEqual(scooped.count, 18 + 6)
        XCTAssertTrue(scooped.allSatisfy { !board[$0].hasPoop })
        XCTAssertFalse(board[c(4, 4)].isScooped, "pocket behind poops stays covered")
        XCTAssertEqual(board.scoopedCount, 24)
    }

    func testFloodScoopOfNumberScoopsOnlyThatTile() throws {
        var board = try makeGame(["*.....", "......", "......", "......", "......"]).board
        XCTAssertEqual(board.floodScoop(from: c(1, 1)), [c(1, 1)])
    }

    func testFloodScoopSkipsFlaggedTiles() throws {
        var board = try makeGame(["......", "......", "......", "......", ".....*"]).board
        board.setMark(.flag, at: c(0, 5))
        let scooped = board.floodScoop(from: c(0, 0))
        XCTAssertFalse(scooped.contains(c(0, 5)))
        XCTAssertFalse(board[c(0, 5)].isScooped)
        XCTAssertEqual(board[c(0, 5)].mark, .flag)
    }

    func testFlagCountTracking() {
        var board = Board(configuration: config)
        board.setMark(.flag, at: c(0, 0))
        board.setMark(.flag, at: c(0, 1))
        XCTAssertEqual(board.flagCount, 2)
        board.setMark(.question, at: c(0, 0))
        XCTAssertEqual(board.flagCount, 1)
        board.setMark(.flag, at: c(0, 1))
        XCTAssertEqual(board.flagCount, 1, "re-setting the same mark is a no-op")
        board.scoopSingle(c(0, 1))
        XCTAssertEqual(board.flagCount, 0, "scooping clears the mark")
    }
}
