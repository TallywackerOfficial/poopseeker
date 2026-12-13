/// A player's annotation on a tile that hasn't been scooped yet.
public enum TileMark: String, Hashable, Codable, Sendable {
    case none
    /// "There's definitely a poop here." Protects the tile from accidental scoops.
    case flag
    /// "Not sure." Optional; only used when question marks are enabled.
    case question
}

/// One patch of litter.
public struct Tile: Hashable, Codable, Sendable {
    public internal(set) var hasPoop: Bool = false
    /// Number of poops in the 8 surrounding tiles.
    public internal(set) var adjacentPoops: Int = 0
    public internal(set) var isScooped: Bool = false
    public internal(set) var mark: TileMark = .none

    public init() {}
}
