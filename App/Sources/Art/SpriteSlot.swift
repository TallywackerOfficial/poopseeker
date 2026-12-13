import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Named places where game art appears. Each has a drawn (vector) default.
///
/// To replace one with commissioned art, add an image set named `assetName`
/// (for example `Sprite-poop`) to `Assets.xcassets`, ideally a PDF or SVG with
/// "Preserve Vector Data" checked. `Sprite` then shows that image instead of the
/// drawing. No code changes needed. See ASSETS.md.
enum SpriteSlot: String, CaseIterable, Sendable {
    case litter
    case clean
    case poop
    case poopHit
    case mark
    case unsureMark
    case wrongMark
    case scoop

    var assetName: String { "Sprite-\(rawValue)" }
}

@MainActor
enum SpriteOverrides {
    private static var cache: [SpriteSlot: Bool] = [:]

    /// Whether the asset catalog contains an override image for `slot`. Looked up once per slot.
    static func hasImage(for slot: SpriteSlot) -> Bool {
        if let cached = cache[slot] { return cached }
        #if canImport(UIKit)
        let found = UIImage(named: slot.assetName) != nil
        #else
        let found = false
        #endif
        cache[slot] = found
        return found
    }
}

/// Shows the asset-catalog override for `slot` if there is one, otherwise the drawn art.
struct Sprite<Drawn: View>: View {
    let slot: SpriteSlot
    @ViewBuilder var drawn: () -> Drawn

    init(_ slot: SpriteSlot, @ViewBuilder drawn: @escaping () -> Drawn) {
        self.slot = slot
        self.drawn = drawn
    }

    var body: some View {
        if SpriteOverrides.hasImage(for: slot) {
            Image(slot.assetName)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .accessibilityHidden(true)
        } else {
            drawn()
        }
    }
}
