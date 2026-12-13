/// Chooses where poops are hidden.
public enum PoopPlacer {
    /// Returns `configuration.poopCount` deterministic poop positions for `seed`.
    ///
    /// `firstScoop` and all of its neighbors are guaranteed to be clean, so the
    /// first scoop always opens an area. If the box is ever too crowded for that
    /// (not possible with a validated configuration), only `firstScoop` itself is kept clean.
    public static func positions(
        for configuration: BoardConfiguration,
        firstScoop: Coordinate,
        seed: UInt64
    ) -> Set<Coordinate> {
        let safeZone = Set(Board.neighborhood(of: firstScoop, in: configuration))
        var candidates = Board.coordinates(in: configuration).filter { !safeZone.contains($0) }
        if candidates.count < configuration.poopCount {
            candidates = Board.coordinates(in: configuration).filter { $0 != firstScoop }
        }

        var generator = SeededGenerator(seed: seed)
        // Partial Fisher–Yates: only the first `poopCount` slots need to be shuffled.
        let count = min(configuration.poopCount, candidates.count)
        for index in 0..<count {
            let swapIndex = index + generator.nextInt(below: candidates.count - index)
            candidates.swapAt(index, swapIndex)
        }
        return Set(candidates.prefix(count))
    }
}
