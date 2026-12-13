import PoopsweeperCore
import SwiftUI

/// A single litter tile. Art comes from `App/Sources/Art` (or asset-catalog overrides, see `SpriteSlot`).
struct TileView: View, Equatable {
    let appearance: TileAppearance
    let size: CGFloat
    /// Picks one of a few litter textures so the box doesn't look stamped.
    var variant = 0

    var body: some View {
        ZStack {
            background
            content
        }
        .frame(width: size, height: size)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityValue(accessibilityValue)
    }

    @ViewBuilder
    private var background: some View {
        switch appearance {
        case .covered, .wrongFlag:
            Sprite(.litter) { LitterTileArt(size: size, variant: variant) }
        case .clean, .poop:
            Sprite(.clean) { CleanTileArt(size: size) }
        }
    }

    @ViewBuilder
    private var content: some View {
        let markInset = size * 0.12
        switch appearance {
        case .covered(.none), .clean(0):
            EmptyView()
        case .covered(.flag):
            Sprite(.mark) { PawMarkArt() }.padding(markInset)
        case .covered(.question):
            Sprite(.unsureMark) { UnsureMarkArt() }.padding(markInset)
        case .clean(let count):
            NumberGlyph(count: count, size: size)
        case .poop(let isTrigger):
            if isTrigger {
                Sprite(.poopHit) { PoopHitArt() }.padding(size * 0.02)
            } else {
                Sprite(.poop) { PoopArt() }.padding(size * 0.1)
            }
        case .wrongFlag:
            Sprite(.wrongMark) { WrongMarkArt() }.padding(markInset)
        }
    }

    private var accessibilityValue: String {
        switch appearance {
        case .covered(.none): "Unscooped"
        case .covered(.flag): "Marked as poop"
        case .covered(.question): "Marked unsure"
        case .clean(0): "Clean"
        case .clean(let count): "Clean, \(count) poop\(count == 1 ? "" : "s") nearby"
        case .poop(true): "Stepped-in poop"
        case .poop: "Poop"
        case .wrongFlag: "Wrong mark"
        }
    }
}

#if DEBUG
#Preview("Tiles") {
    let appearances: [TileAppearance] = [
        .covered(.none), .covered(.flag), .covered(.question), .wrongFlag,
        .poop(isTrigger: false), .poop(isTrigger: true),
    ] + (0...8).map { TileAppearance.clean(adjacentPoops: $0) }
    return LazyVGrid(columns: Array(repeating: GridItem(.fixed(48), spacing: 4), count: 5), spacing: 4) {
        ForEach(appearances.indices, id: \.self) { index in
            TileView(appearance: appearances[index], size: 48, variant: index)
        }
    }
    .padding()
}
#endif
