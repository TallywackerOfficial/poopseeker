@testable import Poopsweeper
import XCTest

final class PaletteTests: XCTestCase {
    private let palettes: [(String, Palette)] = [("light", .light), ("dark", .dark)]

    func testContrastMathMatchesWCAGReferenceValues() {
        XCTAssertEqual(RGB(0x000000).contrast(with: RGB(0xFFFFFF)), 21, accuracy: 0.01)
        XCTAssertEqual(RGB(0x777777).contrast(with: RGB(0xFFFFFF)), 4.48, accuracy: 0.01)
        XCTAssertEqual(RGB(0x123456).contrast(with: RGB(0x123456)), 1, accuracy: 0.0001)
    }

    func testEveryNumberIsReadableOnACleanTile() {
        for (name, palette) in palettes {
            XCTAssertEqual(palette.numbers.count, 8, name)
            for count in 1...8 {
                let ratio = palette.number(count).contrast(with: palette.tray)
                XCTAssertGreaterThanOrEqual(ratio, 4.5, "\(name) number \(count) contrast \(ratio)")
            }
        }
    }

    func testNumberColorsAreDistinct() {
        for (name, palette) in palettes {
            XCTAssertEqual(Set(palette.numbers).count, 8, name)
        }
    }

    func testMarksAreReadableOnTheirBadge() {
        for (name, palette) in palettes {
            for (mark, color) in [("paw", palette.paw), ("wrong", palette.wrong), ("unsure", palette.unsure)] {
                let ratio = color.contrast(with: palette.badge)
                XCTAssertGreaterThanOrEqual(ratio, 4.5, "\(name) \(mark) contrast \(ratio)")
            }
        }
    }

    func testTileAndBadgeOutlinesMeetNonTextContrast() {
        for (name, palette) in palettes {
            XCTAssertGreaterThanOrEqual(palette.litterEdge.contrast(with: palette.tray), 3, "\(name) covered vs clean")
            XCTAssertGreaterThanOrEqual(palette.litterEdge.contrast(with: palette.badge), 3, "\(name) badge outline")
        }
    }

    func testMenuTextIsReadable() {
        for (name, palette) in palettes {
            XCTAssertGreaterThanOrEqual(palette.ink.contrast(with: palette.background), 7, name)
            XCTAssertGreaterThanOrEqual(palette.inkSecondary.contrast(with: palette.background), 4.5, name)
            XCTAssertGreaterThanOrEqual(palette.ink.contrast(with: palette.card), 7, name)
            XCTAssertGreaterThanOrEqual(palette.inkSecondary.contrast(with: palette.card), 4.5, name)
            // Menu icon tiles and top-bar buttons sit on `trayEdge` ("chip").
            XCTAssertGreaterThanOrEqual(palette.ink.contrast(with: palette.trayEdge), 4.5, "\(name) ink on chip")
            // Mark-mode toggle: a card-colored paw on a paw-colored circle.
            XCTAssertGreaterThanOrEqual(palette.card.contrast(with: palette.paw), 3, "\(name) mark-mode toggle")
        }
    }

    func testNumberLookupClampsOutOfRangeCounts() {
        XCTAssertEqual(Palette.light.number(0), Palette.light.number(1))
        XCTAssertEqual(Palette.light.number(9), Palette.light.number(8))
    }
}
