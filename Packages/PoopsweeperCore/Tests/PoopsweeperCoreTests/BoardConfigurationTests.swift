import XCTest
@testable import PoopsweeperCore

final class BoardConfigurationTests: XCTestCase {
    func testPresets() {
        XCTAssertEqual(Difficulty.kitten.configuration, BoardConfiguration(unchecked: 9, columns: 9, poopCount: 10))
        XCTAssertEqual(Difficulty.cat.configuration, BoardConfiguration(unchecked: 16, columns: 16, poopCount: 40))
        XCTAssertEqual(Difficulty.bigCat.configuration, BoardConfiguration(unchecked: 30, columns: 16, poopCount: 99))
        XCTAssertEqual(Difficulty.presets, [.kitten, .cat, .bigCat])
        XCTAssertEqual(Difficulty.presets.map(\.displayName), ["Kitten", "Cat", "Big Cat"])
    }

    func testPresetsAreValid() throws {
        for preset in Difficulty.presets {
            let c = preset.configuration
            XCTAssertNoThrow(try BoardConfiguration(rows: c.rows, columns: c.columns, poopCount: c.poopCount))
        }
    }

    func testValidCustomConfiguration() throws {
        let config = try BoardConfiguration(rows: 12, columns: 8, poopCount: 20)
        XCTAssertEqual(config.tileCount, 96)
        XCTAssertEqual(config.cleanTileCount, 76)
        XCTAssertEqual(Difficulty.custom(config).configuration, config)
        XCTAssertEqual(Difficulty.custom(config).id, "custom-12x8-20")
    }

    func testRejectsOutOfRangeValues() {
        XCTAssertThrowsError(try BoardConfiguration(rows: 4, columns: 9, poopCount: 5)) {
            XCTAssertEqual($0 as? BoardConfiguration.ValidationError, .rowsOutOfRange(4))
        }
        XCTAssertThrowsError(try BoardConfiguration(rows: 9, columns: 31, poopCount: 5)) {
            XCTAssertEqual($0 as? BoardConfiguration.ValidationError, .columnsOutOfRange(31))
        }
        XCTAssertThrowsError(try BoardConfiguration(rows: 9, columns: 9, poopCount: 0))
        // 81 tiles − 9 safe-zone tiles = 72 poops max.
        XCTAssertNoThrow(try BoardConfiguration(rows: 9, columns: 9, poopCount: 72))
        XCTAssertThrowsError(try BoardConfiguration(rows: 9, columns: 9, poopCount: 73)) {
            XCTAssertEqual($0 as? BoardConfiguration.ValidationError, .poopCountOutOfRange(73, allowed: 1...72))
        }
    }

    func testClamped() {
        let config = BoardConfiguration.clamped(rows: 100, columns: 1, poopCount: 10_000)
        XCTAssertEqual(config.rows, 40)
        XCTAssertEqual(config.columns, 5)
        XCTAssertEqual(config.poopCount, 40 * 5 - 9)
        XCTAssertEqual(BoardConfiguration.clamped(rows: 9, columns: 9, poopCount: -3).poopCount, 1)
    }

    func testCodableRoundTripAndValidationOnDecode() throws {
        let config = try BoardConfiguration(rows: 10, columns: 10, poopCount: 15)
        let data = try JSONEncoder().encode(Difficulty.custom(config))
        XCTAssertEqual(try JSONDecoder().decode(Difficulty.self, from: data), .custom(config))

        let invalid = Data(#"{"rows":3,"columns":10,"poopCount":5}"#.utf8)
        XCTAssertThrowsError(try JSONDecoder().decode(BoardConfiguration.self, from: invalid))
    }
}
