import SwiftUI

/// An sRGB color stored as plain numbers, so the palette can be unit-tested for contrast
/// and shared with the macOS art renderer in `Tools/ArtRenderer`.
struct RGB: Hashable, Sendable {
    let red: Double
    let green: Double
    let blue: Double

    init(_ hex: UInt32) {
        red = Double((hex >> 16) & 0xFF) / 255
        green = Double((hex >> 8) & 0xFF) / 255
        blue = Double(hex & 0xFF) / 255
    }

    var color: Color { Color(.sRGB, red: red, green: green, blue: blue) }

    /// WCAG 2.x relative luminance.
    var relativeLuminance: Double {
        func linear(_ channel: Double) -> Double {
            channel <= 0.040_45 ? channel / 12.92 : pow((channel + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }

    /// WCAG 2.x contrast ratio, from 1 (identical) to 21 (black on white).
    func contrast(with other: RGB) -> Double {
        let lighter = max(relativeLuminance, other.relativeLuminance)
        let darker = min(relativeLuminance, other.relativeLuminance)
        return (lighter + 0.05) / (darker + 0.05)
    }
}

/// Every color the game art uses, in one place, for one color scheme.
///
/// All values are original. Contrast requirements are enforced by `PaletteTests`:
/// - numbers 1–8 on a clean tile: ≥ 4.5:1 (WCAG AA for normal text, even though they are large and bold)
/// - the paw/wrong marks on their badge: ≥ 4.5:1
/// - covered-tile edge vs clean tile, and the badge outline (also `litterEdge`) vs the badge:
///   ≥ 3:1 (WCAG 1.4.11 non-text contrast)
struct Palette: Sendable {
    // Litter (covered tiles)
    let litterTop: RGB
    let litterBottom: RGB
    let litterEdge: RGB
    let litterSpeck: RGB

    // Clean, scooped tray
    let tray: RGB
    let trayEdge: RGB

    // Litter box tub around the board
    let boxFloor: RGB
    let rimTop: RGB
    let rimBottom: RGB
    let rimHighlight: RGB

    // Poop sprite
    let poopBody: RGB
    let poopShade: RGB
    let poopHighlight: RGB
    let face: RGB
    let blush: RGB

    // Stepped-in poop
    let splat: RGB
    let splatEdge: RGB

    // Marks
    let badge: RGB
    let paw: RGB
    let wrong: RGB
    let unsure: RGB

    // Scoop tool
    let scoop: RGB
    let scoopEdge: RGB

    // Screens and menus
    let background: RGB
    let card: RGB
    let cardBorder: RGB
    let ink: RGB
    let inkSecondary: RGB

    /// Numbers 1…8, index 0 = "1".
    let numbers: [RGB]

    func number(_ count: Int) -> RGB {
        numbers[min(max(count, 1), numbers.count) - 1]
    }

    static func forScheme(_ scheme: ColorScheme) -> Palette {
        scheme == .dark ? .dark : .light
    }

    static let light = Palette(
        litterTop: RGB(0xDCC59A),
        litterBottom: RGB(0xC4A673),
        litterEdge: RGB(0x8E6E40),
        litterSpeck: RGB(0x9C7E52),
        tray: RGB(0xFAF5EA),
        trayEdge: RGB(0xE3D7BF),
        boxFloor: RGB(0xB99C6C),
        rimTop: RGB(0x5FA3A8),
        rimBottom: RGB(0x3F7F86),
        rimHighlight: RGB(0x9BD0D2),
        poopBody: RGB(0x8A5A3B),
        poopShade: RGB(0x6B4029),
        poopHighlight: RGB(0xC08A62),
        face: RGB(0x3A2316),
        blush: RGB(0xE89A9A),
        splat: RGB(0xF08A5D),
        splatEdge: RGB(0xC9573A),
        badge: RGB(0xFFF8EE),
        paw: RGB(0xB8365E),
        wrong: RGB(0xB3261E),
        unsure: RGB(0x4E3C2A),
        scoop: RGB(0xF2B84B),
        scoopEdge: RGB(0xB07A16),
        background: RGB(0xFBF6EC),
        card: RGB(0xFFFDF8),
        cardBorder: RGB(0xE6DAC2),
        ink: RGB(0x3B2E22),
        inkSecondary: RGB(0x6E5E4C),
        numbers: [
            RGB(0x1F6F7A), // 1 teal
            RGB(0x4A6B1E), // 2 moss
            RGB(0xA8501A), // 3 rust
            RGB(0x6B3A8C), // 4 plum
            RGB(0x9E2B35), // 5 brick
            RGB(0x1D5C4E), // 6 pine
            RGB(0x5A3A22), // 7 espresso
            RGB(0x4A5260), // 8 slate
        ]
    )

    static let dark = Palette(
        litterTop: RGB(0xA8936F),
        litterBottom: RGB(0x8C7856),
        litterEdge: RGB(0xC9B38C),
        litterSpeck: RGB(0x6E5C40),
        tray: RGB(0x2E2822),
        trayEdge: RGB(0x463D33),
        boxFloor: RGB(0x3A3129),
        rimTop: RGB(0x3E7D83),
        rimBottom: RGB(0x2A5C62),
        rimHighlight: RGB(0x6FB3B7),
        poopBody: RGB(0x9A6845),
        poopShade: RGB(0x714630),
        poopHighlight: RGB(0xC99670),
        face: RGB(0x2A170D),
        blush: RGB(0xD98585),
        splat: RGB(0xD9583F),
        splatEdge: RGB(0xA93A26),
        badge: RGB(0x2A221E),
        paw: RGB(0xF07FA0),
        wrong: RGB(0xFF8A7E),
        unsure: RGB(0xEADCC4),
        scoop: RGB(0xE9AE42),
        scoopEdge: RGB(0xB27C18),
        background: RGB(0x1C1915),
        card: RGB(0x26211C),
        cardBorder: RGB(0x3D352C),
        ink: RGB(0xF3E9DA),
        inkSecondary: RGB(0xB5A690),
        numbers: [
            RGB(0x6CCAD6), // 1 teal
            RGB(0xA9CF6A), // 2 moss
            RGB(0xF2A066), // 3 rust
            RGB(0xC9A2EE), // 4 plum
            RGB(0xF08A8F), // 5 brick
            RGB(0x6FD1B5), // 6 pine
            RGB(0xE0BE96), // 7 espresso
            RGB(0xC3CBD8), // 8 slate
        ]
    )
}

private struct PaletteKey: EnvironmentKey {
    static let defaultValue: Palette? = nil
}

extension EnvironmentValues {
    /// Forces a palette (e.g. for snapshot rendering). `nil` means "follow the color scheme".
    var paletteOverride: Palette? {
        get { self[PaletteKey.self] }
        set { self[PaletteKey.self] = newValue }
    }
}

/// Resolves the palette for the current color scheme. Use inside sprite views.
@propertyWrapper
struct ArtPalette: DynamicProperty {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.paletteOverride) private var override

    var wrappedValue: Palette { override ?? Palette.forScheme(scheme) }
}
