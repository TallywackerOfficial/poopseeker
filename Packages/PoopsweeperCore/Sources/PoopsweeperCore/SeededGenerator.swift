/// A small, fast, deterministic random number generator (SplitMix64).
///
/// The standard library's `shuffle(using:)` and `random(in:using:)` algorithms are
/// implementation details that may change between Swift releases, so poop placement
/// uses this generator together with its own `nextInt(below:)` and Fisher–Yates shuffle
/// to keep a given seed producing the same box on every OS version (useful for daily
/// challenges, replays and bug reports).
public struct SeededGenerator: RandomNumberGenerator, Sendable {
    private var state: UInt64

    public init(seed: UInt64) {
        state = seed
    }

    public mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    /// Returns an unbiased integer in `0..<bound` using rejection sampling.
    public mutating func nextInt(below bound: Int) -> Int {
        precondition(bound > 0, "bound must be positive")
        let bound = UInt64(bound)
        let threshold = (0 &- bound) % bound // == 2^64 mod bound
        while true {
            let value = next()
            if value >= threshold {
                return Int(value % bound)
            }
        }
    }
}
