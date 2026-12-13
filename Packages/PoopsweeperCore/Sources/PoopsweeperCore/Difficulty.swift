/// Difficulty presets, named after increasingly prolific cats.
public enum Difficulty: Hashable, Codable, Sendable, Identifiable {
    /// 9×9 box, 10 poops.
    case kitten
    /// 16×16 box, 40 poops.
    case cat
    /// 16 columns × 30 rows (portrait-friendly), 99 poops.
    case bigCat
    case custom(BoardConfiguration)

    public static let presets: [Difficulty] = [.kitten, .cat, .bigCat]

    public var configuration: BoardConfiguration {
        switch self {
        case .kitten: BoardConfiguration(unchecked: 9, columns: 9, poopCount: 10)
        case .cat: BoardConfiguration(unchecked: 16, columns: 16, poopCount: 40)
        case .bigCat: BoardConfiguration(unchecked: 30, columns: 16, poopCount: 99)
        case .custom(let configuration): configuration
        }
    }

    public var displayName: String {
        switch self {
        case .kitten: "Kitten"
        case .cat: "Cat"
        case .bigCat: "Big Cat"
        case .custom: "Custom"
        }
    }

    public var id: String {
        switch self {
        case .kitten: "kitten"
        case .cat: "cat"
        case .bigCat: "bigCat"
        case .custom(let c): "custom-\(c.rows)x\(c.columns)-\(c.poopCount)"
        }
    }
}
