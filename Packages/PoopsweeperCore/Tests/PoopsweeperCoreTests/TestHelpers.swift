import Foundation
@testable import PoopsweeperCore

/// Builds a game from an ASCII layout: `*` = poop, anything else = clean.
func makeGame(_ layout: [String], allowsQuestionMarks: Bool = false) throws -> Game {
    let poops = layout.enumerated().flatMap { row, line in
        line.enumerated().compactMap { column, char in
            char == "*" ? Coordinate(row: row, column: column) : nil
        }
    }
    let configuration = try BoardConfiguration(
        rows: layout.count,
        columns: layout[0].count,
        poopCount: poops.count
    )
    let board = Board(configuration: configuration, poops: poops)
    return Game(difficulty: .custom(configuration), board: board, allowsQuestionMarks: allowsQuestionMarks)
}

func c(_ row: Int, _ column: Int) -> Coordinate { Coordinate(row: row, column: column) }

let t0 = Date(timeIntervalSinceReferenceDate: 0)
