@testable import Poopsweeper
import XCTest

@MainActor
final class SpriteSlotTests: XCTestCase {
    func testAssetNamesAreUnique() {
        let names = SpriteSlot.allCases.map(\.assetName)
        XCTAssertEqual(Set(names).count, names.count)
    }

    func testNoOverridesShipYetSoDrawnArtIsUsed() {
        // When commissioned art lands as `Sprite-<slot>` image sets, update this test.
        for slot in SpriteSlot.allCases {
            XCTAssertFalse(SpriteOverrides.hasImage(for: slot), slot.assetName)
        }
    }

    func testLitterVariantsAreInRangeAndVaried() {
        var seen = Set<Int>()
        for row in 0..<30 {
            for column in 0..<30 {
                let variant = BoardView.litterVariant(row: row, column: column)
                XCTAssertTrue((0..<4).contains(variant))
                seen.insert(variant)
            }
        }
        XCTAssertEqual(seen.count, 4)
    }
}
