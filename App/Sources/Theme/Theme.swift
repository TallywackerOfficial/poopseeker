import SwiftUI

/// Placeholder palette: warm litter-box tones. Replace when real art direction lands.
enum Theme {
    static let accent = Color("AccentColor")

    /// Untouched litter.
    static let litter = Color(red: 0.86, green: 0.78, blue: 0.62)
    static let litterHighlight = Color(red: 0.93, green: 0.87, blue: 0.74)
    /// Clean tray revealed under a scooped tile.
    static let tray = Color(red: 0.97, green: 0.95, blue: 0.90)
    static let trayBorder = Color(red: 0.88, green: 0.84, blue: 0.76)
    static let boxRim = Color(red: 0.36, green: 0.55, blue: 0.62)
    static let poopBackground = Color(red: 0.93, green: 0.55, blue: 0.45)
    static let mark = Color(red: 0.80, green: 0.30, blue: 0.40)

    /// Number colors. Deliberately an original, earthy set (not the classic blue/green/red sequence).
    static func numberColor(_ count: Int) -> Color {
        switch count {
        case 1: Color(red: 0.22, green: 0.47, blue: 0.55) // teal
        case 2: Color(red: 0.42, green: 0.55, blue: 0.22) // moss
        case 3: Color(red: 0.78, green: 0.42, blue: 0.16) // pumpkin
        case 4: Color(red: 0.45, green: 0.27, blue: 0.58) // plum
        case 5: Color(red: 0.62, green: 0.20, blue: 0.24) // brick
        case 6: Color(red: 0.16, green: 0.40, blue: 0.40) // pine
        case 7: Color(red: 0.30, green: 0.22, blue: 0.16) // espresso
        default: Color(red: 0.45, green: 0.45, blue: 0.45) // slate
        }
    }
}
