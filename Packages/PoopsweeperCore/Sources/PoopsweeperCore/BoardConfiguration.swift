/// The dimensions of a litter box and how many poops are hidden in it.
///
/// A configuration is always valid: there is always room for the 3×3 safe zone
/// around the first scoop in addition to every poop.
public struct BoardConfiguration: Hashable, Codable, Sendable {
    public static let rowRange = 5...40
    public static let columnRange = 5...30
    public static let minimumPoops = 1
    /// Maximum size of the guaranteed-clean area around the first scoop (the tile plus its 8 neighbors).
    public static let safeZoneSize = 9

    public let rows: Int
    public let columns: Int
    public let poopCount: Int

    public var tileCount: Int { rows * columns }
    public var cleanTileCount: Int { tileCount - poopCount }

    public static func maximumPoops(rows: Int, columns: Int) -> Int {
        max(minimumPoops, rows * columns - safeZoneSize)
    }

    public enum ValidationError: Error, Equatable, Sendable {
        case rowsOutOfRange(Int)
        case columnsOutOfRange(Int)
        case poopCountOutOfRange(Int, allowed: ClosedRange<Int>)
    }

    /// Creates a validated configuration.
    public init(rows: Int, columns: Int, poopCount: Int) throws {
        guard Self.rowRange.contains(rows) else { throw ValidationError.rowsOutOfRange(rows) }
        guard Self.columnRange.contains(columns) else { throw ValidationError.columnsOutOfRange(columns) }
        let allowed = Self.minimumPoops...Self.maximumPoops(rows: rows, columns: columns)
        guard allowed.contains(poopCount) else {
            throw ValidationError.poopCountOutOfRange(poopCount, allowed: allowed)
        }
        self.init(unchecked: rows, columns: columns, poopCount: poopCount)
    }

    /// Creates a configuration by clamping every value into its allowed range. Handy for UI steppers.
    public static func clamped(rows: Int, columns: Int, poopCount: Int) -> BoardConfiguration {
        let rows = min(max(rows, rowRange.lowerBound), rowRange.upperBound)
        let columns = min(max(columns, columnRange.lowerBound), columnRange.upperBound)
        let poops = min(max(poopCount, minimumPoops), maximumPoops(rows: rows, columns: columns))
        return BoardConfiguration(unchecked: rows, columns: columns, poopCount: poops)
    }

    init(unchecked rows: Int, columns: Int, poopCount: Int) {
        self.rows = rows
        self.columns = columns
        self.poopCount = poopCount
    }

    private enum CodingKeys: String, CodingKey { case rows, columns, poopCount }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(
            rows: container.decode(Int.self, forKey: .rows),
            columns: container.decode(Int.self, forKey: .columns),
            poopCount: container.decode(Int.self, forKey: .poopCount)
        )
    }
}
