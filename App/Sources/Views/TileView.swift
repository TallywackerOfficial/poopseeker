import PoopsweeperCore
import SwiftUI

/// A single litter tile. Placeholder visuals: shapes, SF Symbols and emoji.
struct TileView: View, Equatable {
    let appearance: TileAppearance
    let size: CGFloat

    var body: some View {
        ZStack {
            background
            content
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.18))
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityValue(accessibilityValue)
    }

    @ViewBuilder
    private var background: some View {
        switch appearance {
        case .covered, .wrongFlag:
            LinearGradient(
                colors: [Theme.litterHighlight, Theme.litter],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .clean:
            Theme.tray.overlay(RoundedRectangle(cornerRadius: size * 0.18).strokeBorder(Theme.trayBorder))
        case .poop(let isTrigger):
            isTrigger ? Theme.poopBackground : Theme.tray
        }
    }

    @ViewBuilder
    private var content: some View {
        switch appearance {
        case .covered(.none):
            EmptyView()
        case .covered(.flag):
            Image(systemName: "pawprint.fill")
                .font(.system(size: size * 0.5, weight: .bold))
                .foregroundStyle(Theme.mark)
        case .covered(.question):
            Image(systemName: "questionmark")
                .font(.system(size: size * 0.5, weight: .heavy))
                .foregroundStyle(.secondary)
        case .clean(let count) where count > 0:
            Text("\(count)")
                .font(.system(size: size * 0.6, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.numberColor(count))
        case .clean:
            EmptyView()
        case .poop:
            Text("💩").font(.system(size: size * 0.62))
        case .wrongFlag:
            Image(systemName: "xmark")
                .font(.system(size: size * 0.55, weight: .heavy))
                .foregroundStyle(Theme.mark)
        }
    }

    private var accessibilityValue: String {
        switch appearance {
        case .covered(.none): "Unscooped"
        case .covered(.flag): "Marked as poop"
        case .covered(.question): "Marked unsure"
        case .clean(0): "Clean"
        case .clean(let count): "Clean, \(count) poop\(count == 1 ? "" : "s") nearby"
        case .poop: "Poop"
        case .wrongFlag: "Wrong mark"
        }
    }
}
