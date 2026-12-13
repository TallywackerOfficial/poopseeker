/// The litter box grid. A value type: every mutation produces a new board state.
public struct Board: Hashable, Codable, Sendable {
    public let configuration: BoardConfiguration
    public private(set) var tiles: [Tile]
    /// Poops are placed lazily on the first scoop so that the first scoop is always safe.
    public private(set) var poopsPlaced: Bool = false
    public private(set) var scoopedCount: Int = 0
    public private(set) var flagCount: Int = 0

    public var rows: Int { configuration.rows }
    public var columns: Int { configuration.columns }

    /// An empty box; poops will be placed on the first scoop.
    public init(configuration: BoardConfiguration) {
        self.configuration = configuration
        tiles = Array(repeating: Tile(), count: configuration.tileCount)
    }

    /// A box with poops at explicit positions. Positions outside the box are ignored.
    /// Primarily for tests, tutorials and hand-made puzzles.
    public init(configuration: BoardConfiguration, poops: some Sequence<Coordinate>) {
        self.init(configuration: configuration)
        placePoops(at: Set(poops))
    }

    // MARK: Geometry

    public func contains(_ coordinate: Coordinate) -> Bool {
        (0..<rows).contains(coordinate.row) && (0..<columns).contains(coordinate.column)
    }

    public subscript(_ coordinate: Coordinate) -> Tile {
        tiles[index(of: coordinate)]
    }

    public var allCoordinates: [Coordinate] { Self.coordinates(in: configuration) }

    /// Up to 8 in-bounds neighbors, excluding `coordinate` itself.
    public func neighbors(of coordinate: Coordinate) -> [Coordinate] {
        Self.neighborhood(of: coordinate, in: configuration).filter { $0 != coordinate }
    }

    static func coordinates(in configuration: BoardConfiguration) -> [Coordinate] {
        (0..<configuration.rows).flatMap { row in
            (0..<configuration.columns).map { Coordinate(row: row, column: $0) }
        }
    }

    /// `coordinate` plus its in-bounds neighbors.
    static func neighborhood(of coordinate: Coordinate, in configuration: BoardConfiguration) -> [Coordinate] {
        var result: [Coordinate] = []
        result.reserveCapacity(9)
        for row in (coordinate.row - 1)...(coordinate.row + 1) where (0..<configuration.rows).contains(row) {
            for column in (coordinate.column - 1)...(coordinate.column + 1)
            where (0..<configuration.columns).contains(column) {
                result.append(Coordinate(row: row, column: column))
            }
        }
        return result
    }

    private func index(of coordinate: Coordinate) -> Int {
        precondition(contains(coordinate), "\(coordinate) is outside the litter box")
        return coordinate.row * columns + coordinate.column
    }

    // MARK: Mutation (used by Game)

    mutating func placePoops(avoiding firstScoop: Coordinate, seed: UInt64) {
        placePoops(at: PoopPlacer.positions(for: configuration, firstScoop: firstScoop, seed: seed))
    }

    private mutating func placePoops(at positions: Set<Coordinate>) {
        for coordinate in positions where contains(coordinate) {
            tiles[index(of: coordinate)].hasPoop = true
        }
        for coordinate in allCoordinates {
            tiles[index(of: coordinate)].adjacentPoops = neighbors(of: coordinate).filter { self[$0].hasPoop }.count
        }
        poopsPlaced = true
    }

    mutating func setMark(_ mark: TileMark, at coordinate: Coordinate) {
        let i = index(of: coordinate)
        let old = tiles[i].mark
        guard old != mark else { return }
        tiles[i].mark = mark
        if old == .flag { flagCount -= 1 }
        if mark == .flag { flagCount += 1 }
    }

    /// Scoops a single tile (even if it hides a poop). Returns `true` if it was newly scooped.
    @discardableResult
    mutating func scoopSingle(_ coordinate: Coordinate) -> Bool {
        let i = index(of: coordinate)
        guard !tiles[i].isScooped else { return false }
        setMark(.none, at: coordinate)
        tiles[i].isScooped = true
        scoopedCount += 1
        return true
    }

    /// Scoops `start` and, if it has no adjacent poops, flood-fills outward through
    /// connected zero tiles, scooping their numbered borders too. Flagged tiles are never
    /// scooped by the flood. Returns the newly scooped coordinates in BFS order.
    mutating func floodScoop(from start: Coordinate) -> [Coordinate] {
        guard !self[start].isScooped else { return [] }
        var scooped: [Coordinate] = []
        var queue: [Coordinate] = [start]
        var head = 0
        scoopSingle(start)
        scooped.append(start)
        while head < queue.count {
            let current = queue[head]
            head += 1
            guard self[current].adjacentPoops == 0, !self[current].hasPoop else { continue }
            for neighbor in neighbors(of: current) {
                let tile = self[neighbor]
                guard !tile.isScooped, tile.mark != .flag, !tile.hasPoop else { continue }
                scoopSingle(neighbor)
                scooped.append(neighbor)
                queue.append(neighbor)
            }
        }
        return scooped
    }
}
