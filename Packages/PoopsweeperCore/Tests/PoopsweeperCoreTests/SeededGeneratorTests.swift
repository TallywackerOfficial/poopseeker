import XCTest
@testable import PoopsweeperCore

final class SeededGeneratorTests: XCTestCase {
    func testSameSeedProducesSameSequence() {
        var a = SeededGenerator(seed: 42)
        var b = SeededGenerator(seed: 42)
        for _ in 0..<100 { XCTAssertEqual(a.next(), b.next()) }
    }

    func testDifferentSeedsDiverge() {
        var a = SeededGenerator(seed: 1)
        var b = SeededGenerator(seed: 2)
        let first = (0..<10).map { _ in a.next() }
        let second = (0..<10).map { _ in b.next() }
        XCTAssertNotEqual(first, second)
    }

    func testKnownSplitMix64Values() {
        // Reference values for SplitMix64 seeded with 0. Guards against accidental algorithm changes,
        // which would silently change every seeded box.
        var generator = SeededGenerator(seed: 0)
        XCTAssertEqual(generator.next(), 0xE220_A839_7B1D_CDAF)
        XCTAssertEqual(generator.next(), 0x6E78_9E6A_A1B9_65F4)
    }

    func testNextIntStaysInBoundsAndCoversRange() {
        var generator = SeededGenerator(seed: 7)
        var seen = Set<Int>()
        for _ in 0..<1_000 {
            let value = generator.nextInt(below: 6)
            XCTAssertTrue((0..<6).contains(value))
            seen.insert(value)
        }
        XCTAssertEqual(seen, Set(0..<6))
    }

    func testNextIntBelowOneIsZero() {
        var generator = SeededGenerator(seed: 99)
        XCTAssertEqual(generator.nextInt(below: 1), 0)
    }
}
