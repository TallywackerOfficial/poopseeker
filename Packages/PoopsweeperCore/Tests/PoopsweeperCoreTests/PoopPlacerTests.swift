import XCTest
@testable import PoopsweeperCore

final class PoopPlacerTests: XCTestCase {
    func testPlacesExactCountAndKeepsSafeZoneClean() {
        let configuration = Difficulty.bigCat.configuration
        let firstScoops = [c(0, 0), c(0, 15), c(29, 0), c(29, 15), c(15, 8), c(0, 7), c(14, 0)]
        for seed in UInt64(0)..<50 {
            for first in firstScoops {
                let poops = PoopPlacer.positions(for: configuration, firstScoop: first, seed: seed)
                XCTAssertEqual(poops.count, configuration.poopCount)
                let safeZone = Board.neighborhood(of: first, in: configuration)
                XCTAssertTrue(poops.isDisjoint(with: safeZone), "seed \(seed), first \(first)")
                XCTAssertTrue(poops.allSatisfy { $0.row < 30 && $0.column < 16 && $0.row >= 0 && $0.column >= 0 })
            }
        }
    }

    func testIsDeterministicForSeedAndFirstScoop() {
        let configuration = Difficulty.cat.configuration
        let a = PoopPlacer.positions(for: configuration, firstScoop: c(5, 5), seed: 1234)
        let b = PoopPlacer.positions(for: configuration, firstScoop: c(5, 5), seed: 1234)
        let other = PoopPlacer.positions(for: configuration, firstScoop: c(5, 5), seed: 4321)
        XCTAssertEqual(a, b)
        XCTAssertNotEqual(a, other)
    }

    func testMaximumDensityFillsEverythingOutsideSafeZone() throws {
        let configuration = try BoardConfiguration(rows: 5, columns: 5, poopCount: 16)
        let poops = PoopPlacer.positions(for: configuration, firstScoop: c(2, 2), seed: 9)
        let expected = Set(Board.coordinates(in: configuration))
            .subtracting(Board.neighborhood(of: c(2, 2), in: configuration))
        XCTAssertEqual(poops, expected)
    }

    func testCornerFirstScoopHasSmallerSafeZone() throws {
        // A corner neighborhood is only 4 tiles; the exclusion must still be exact.
        let configuration = try BoardConfiguration(rows: 5, columns: 5, poopCount: 16)
        let poops = PoopPlacer.positions(for: configuration, firstScoop: c(0, 0), seed: 3)
        XCTAssertEqual(poops.count, 16)
        XCTAssertTrue(poops.isDisjoint(with: [c(0, 0), c(0, 1), c(1, 0), c(1, 1)]))
    }
}
