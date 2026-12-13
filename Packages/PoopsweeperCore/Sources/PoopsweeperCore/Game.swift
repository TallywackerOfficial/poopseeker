import Foundation

public enum GameStatus: Hashable, Codable, Sendable {
    /// No tile scooped yet; poops may not be placed yet.
    case ready
    case playing
    /// Every clean tile has been scooped.
    case won
    /// A poop was scooped at `trigger`.
    case lost(trigger: Coordinate)

    public var isFinished: Bool {
        switch self {
        case .won, .lost: true
        case .ready, .playing: false
        }
    }
}

/// What a move did. The UI uses this to pick haptics, sounds and animations.
public enum MoveOutcome: Hashable, Sendable {
    /// The move wasn't allowed or changed nothing.
    case ignored
    case scooped([Coordinate])
    case marked(Coordinate, TileMark)
    case won(scooped: [Coordinate])
    case lost(trigger: Coordinate)
}

/// How a tile should be drawn, derived from tile state plus game status.
public enum TileAppearance: Hashable, Sendable {
    case covered(TileMark)
    case clean(adjacentPoops: Int)
    /// A revealed poop. `isTrigger` is the one that ended the game.
    case poop(isTrigger: Bool)
    /// Shown after a loss on a flagged tile that was actually clean.
    case wrongFlag
}

/// A full round of Poopsweeper. Value type; all time-dependent calls take an explicit `now`.
public struct Game: Hashable, Codable, Sendable {
    public let difficulty: Difficulty
    public let seed: UInt64
    /// When `true`, marking cycles none → flag → question → none; otherwise none ↔ flag.
    public var allowsQuestionMarks: Bool
    public private(set) var board: Board
    public private(set) var status: GameStatus = .ready
    public private(set) var clock = GameClock()

    public init(
        difficulty: Difficulty,
        seed: UInt64 = UInt64.random(in: .min ... .max),
        allowsQuestionMarks: Bool = false
    ) {
        self.difficulty = difficulty
        self.seed = seed
        self.allowsQuestionMarks = allowsQuestionMarks
        board = Board(configuration: difficulty.configuration)
    }

    /// A game on a pre-built board (poops already placed). The first scoop is *not* protected.
    public init(difficulty: Difficulty, board: Board, allowsQuestionMarks: Bool = false) {
        precondition(board.configuration == difficulty.configuration, "board does not match difficulty")
        self.difficulty = difficulty
        seed = 0
        self.allowsQuestionMarks = allowsQuestionMarks
        self.board = board
    }

    public var configuration: BoardConfiguration { board.configuration }

    /// Poops minus flags placed. May go negative if the player over-flags.
    public var poopsRemaining: Int { configuration.poopCount - board.flagCount }

    public var isFinished: Bool { status.isFinished }

    public func elapsed(at now: Date) -> TimeInterval { clock.elapsed(at: now) }

    // MARK: Moves

    /// Scoops a covered, unflagged tile. The first scoop of a game is always safe and opens an area.
    @discardableResult
    public mutating func scoop(_ coordinate: Coordinate, at now: Date = Date()) -> MoveOutcome {
        guard !isFinished, board.contains(coordinate) else { return .ignored }
        let tile = board[coordinate]
        guard !tile.isScooped, tile.mark != .flag else { return .ignored }

        beginIfNeeded(firstScoop: coordinate, at: now)

        if board[coordinate].hasPoop {
            return lose(trigger: coordinate, at: now)
        }
        let scooped = board.floodScoop(from: coordinate)
        return finishMove(scooped: scooped, at: now)
    }

    /// "Chording": on a scooped number whose flagged neighbors equal its number,
    /// scoops every other covered, unflagged neighbor. A wrong flag means a poop gets scooped.
    @discardableResult
    public mutating func chord(_ coordinate: Coordinate, at now: Date = Date()) -> MoveOutcome {
        guard status == .playing, board.contains(coordinate) else { return .ignored }
        let tile = board[coordinate]
        guard tile.isScooped, tile.adjacentPoops > 0 else { return .ignored }

        let neighbors = board.neighbors(of: coordinate)
        let flagged = neighbors.filter { board[$0].mark == .flag }.count
        guard flagged == tile.adjacentPoops else { return .ignored }

        let targets = neighbors.filter { !board[$0].isScooped && board[$0].mark != .flag }
        guard !targets.isEmpty else { return .ignored }

        clock.resume(at: now)
        if let poop = targets.first(where: { board[$0].hasPoop }) {
            return lose(trigger: poop, at: now)
        }
        let scooped = targets.flatMap { board.floodScoop(from: $0) }
        return finishMove(scooped: scooped, at: now)
    }

    /// Convenience for a primary tap: scoop a covered tile, or chord a scooped number.
    @discardableResult
    public mutating func scoopOrChord(_ coordinate: Coordinate, at now: Date = Date()) -> MoveOutcome {
        guard board.contains(coordinate) else { return .ignored }
        return board[coordinate].isScooped ? chord(coordinate, at: now) : scoop(coordinate, at: now)
    }

    /// Cycles the mark on a covered tile.
    @discardableResult
    public mutating func toggleMark(_ coordinate: Coordinate) -> MoveOutcome {
        guard !isFinished, board.contains(coordinate), !board[coordinate].isScooped else { return .ignored }
        let next: TileMark = switch board[coordinate].mark {
        case .none: .flag
        case .flag: allowsQuestionMarks ? .question : .none
        case .question: .none
        }
        board.setMark(next, at: coordinate)
        return .marked(coordinate, next)
    }

    // MARK: Pausing

    public mutating func pause(at now: Date = Date()) {
        guard status == .playing else { return }
        clock.pause(at: now)
    }

    public mutating func resume(at now: Date = Date()) {
        guard status == .playing else { return }
        clock.resume(at: now)
    }

    // MARK: Presentation

    public func appearance(at coordinate: Coordinate) -> TileAppearance {
        let tile = board[coordinate]
        if case .lost(let trigger) = status {
            if tile.hasPoop, tile.mark != .flag { return .poop(isTrigger: coordinate == trigger) }
            if !tile.hasPoop, tile.mark == .flag { return .wrongFlag }
        }
        if tile.isScooped {
            return tile.hasPoop ? .poop(isTrigger: false) : .clean(adjacentPoops: tile.adjacentPoops)
        }
        return .covered(tile.mark)
    }

    // MARK: Private

    private mutating func beginIfNeeded(firstScoop: Coordinate, at now: Date) {
        if status == .ready {
            if !board.poopsPlaced {
                board.placePoops(avoiding: firstScoop, seed: seed)
            }
            status = .playing
            clock.start(at: now)
        } else {
            clock.resume(at: now)
        }
    }

    private mutating func finishMove(scooped: [Coordinate], at now: Date) -> MoveOutcome {
        guard board.scoopedCount == configuration.cleanTileCount else { return .scooped(scooped) }
        status = .won
        clock.stop(at: now)
        // Tidy up: flag every remaining poop so the counter reads zero.
        for coordinate in board.allCoordinates where board[coordinate].hasPoop {
            board.setMark(.flag, at: coordinate)
        }
        return .won(scooped: scooped)
    }

    private mutating func lose(trigger: Coordinate, at now: Date) -> MoveOutcome {
        board.scoopSingle(trigger)
        status = .lost(trigger: trigger)
        clock.stop(at: now)
        return .lost(trigger: trigger)
    }
}
