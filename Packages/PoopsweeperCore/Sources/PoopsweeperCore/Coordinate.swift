/// A position on the litter box grid. `row` 0 is the top row, `column` 0 the leftmost column.
public struct Coordinate: Hashable, Codable, Sendable, CustomStringConvertible {
    public var row: Int
    public var column: Int

    public init(row: Int, column: Int) {
        self.row = row
        self.column = column
    }

    public var description: String { "(\(row), \(column))" }
}
