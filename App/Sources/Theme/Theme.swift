import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Semantic colors for screens and controls. They follow light/dark mode automatically.
/// Sprite views read `Palette` directly via `@ArtPalette` instead.
enum Theme {
    static let accent = Color("AccentColor")

    static let background = adaptive(\.background)
    static let card = adaptive(\.card)
    static let cardBorder = adaptive(\.cardBorder)
    static let ink = adaptive(\.ink)
    static let inkSecondary = adaptive(\.inkSecondary)
    static let litter = adaptive(\.litterTop)
    static let chip = adaptive(\.trayEdge)
    static let mark = adaptive(\.paw)
    static let rim = adaptive(\.rimBottom)

    static func numberColor(_ count: Int) -> Color {
        Color(light: Palette.light.number(count), dark: Palette.dark.number(count))
    }

    private static func adaptive(_ keyPath: KeyPath<Palette, RGB>) -> Color {
        Color(light: Palette.light[keyPath: keyPath], dark: Palette.dark[keyPath: keyPath])
    }
}

extension Color {
    /// A color that resolves to `light` or `dark` with the current trait collection / appearance.
    init(light: RGB, dark: RGB) {
        #if canImport(UIKit)
        self.init(uiColor: UIColor { traits in
            let rgb = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: rgb.red, green: rgb.green, blue: rgb.blue, alpha: 1)
        })
        #elseif canImport(AppKit)
        self.init(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            let rgb = isDark ? dark : light
            return NSColor(srgbRed: rgb.red, green: rgb.green, blue: rgb.blue, alpha: 1)
        })
        #else
        self = light.color
        #endif
    }
}
