// Renders the app's SwiftUI vector art to PNG files. Built and run by render.sh.
// Not part of the app target.
import AppKit
import SwiftUI

@main
struct ArtRenderer {
    static func main() {
        let root = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? FileManager.default.currentDirectoryPath)
        MainActor.assumeIsolated {
            do {
                try renderIcon(to: root.appendingPathComponent("App/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png"))
                for (name, palette, scheme) in [("light", Palette.light, ColorScheme.light), ("dark", Palette.dark, ColorScheme.dark)] {
                    let sheet = SpriteSheet(palette: palette)
                        .environment(\.paletteOverride, palette)
                        .environment(\.colorScheme, scheme)
                    try render(sheet, scale: 2, opaque: true, to: root.appendingPathComponent("Art/previews/sprites-\(name).png"))
                }
            } catch {
                FileHandle.standardError.write(Data("art-renderer: \(error)\n".utf8))
                exit(1)
            }
        }
    }

    @MainActor
    static func renderIcon(to url: URL) throws {
        try render(AppIconArt(), scale: 1, opaque: true, to: url)
    }

    /// Renders `view` and writes a PNG. `opaque` flattens onto an RGB context with no alpha channel
    /// (required for the App Store icon).
    @MainActor
    static func render(_ view: some View, scale: CGFloat, opaque: Bool, to url: URL) throws {
        let renderer = ImageRenderer(content: view)
        renderer.scale = scale
        guard var image = renderer.cgImage else { throw RenderError.renderFailed(url.lastPathComponent) }
        if opaque {
            guard let context = CGContext(
                data: nil,
                width: image.width,
                height: image.height,
                bitsPerComponent: 8,
                bytesPerRow: 0,
                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
            ) else { throw RenderError.renderFailed(url.lastPathComponent) }
            context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
            context.fill(CGRect(x: 0, y: 0, width: image.width, height: image.height))
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            guard let flattened = context.makeImage() else { throw RenderError.renderFailed(url.lastPathComponent) }
            image = flattened
        }
        let rep = NSBitmapImageRep(cgImage: image)
        guard let data = rep.representation(using: .png, properties: [:]) else {
            throw RenderError.renderFailed(url.lastPathComponent)
        }
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: url)
        print("wrote \(url.path) (\(image.width)x\(image.height))")
    }

    enum RenderError: Error { case renderFailed(String) }
}

/// Every sprite and state on one sheet, for reviewing the art in light and dark mode.
private struct SpriteSheet: View {
    let palette: Palette
    private let tile: CGFloat = 56

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            row("Litter (4 variants) · clean · numbers 1–8") {
                ForEach(0..<4, id: \.self) { LitterTileArt(size: tile, variant: $0) }
                CleanTileArt(size: tile)
                ForEach(1...8, id: \.self) { count in
                    ZStack { CleanTileArt(size: tile); NumberGlyph(count: count, size: tile) }
                }
            }
            row("Paw mark · unsure mark · wrong mark · poop (revealed) · poop (stepped in)") {
                ZStack { LitterTileArt(size: tile); PawMarkArt().padding(tile * 0.12) }.frame(width: tile, height: tile)
                ZStack { LitterTileArt(size: tile, variant: 1); UnsureMarkArt().padding(tile * 0.12) }.frame(width: tile, height: tile)
                ZStack { LitterTileArt(size: tile, variant: 2); WrongMarkArt().padding(tile * 0.12) }.frame(width: tile, height: tile)
                ZStack { CleanTileArt(size: tile); PoopArt().padding(tile * 0.1) }.frame(width: tile, height: tile)
                ZStack { CleanTileArt(size: tile); PoopHitArt().padding(tile * 0.02) }.frame(width: tile, height: tile)
            }
            row("Props") {
                ScoopArt().frame(width: 96, height: 96)
                PoopArt().frame(width: 96, height: 96)
                PoopHitArt().frame(width: 96, height: 96)
                PawArt().frame(width: 72, height: 72)
                LitterboxScene().frame(width: 180, height: 180)
            }
            row("Board in litterbox frame") {
                miniBoard.litterboxFrame()
            }
        }
        .padding(28)
        .background(palette.background.color)
    }

    private var miniBoard: some View {
        let layout: [[Int]] = [
            [-1, -1, -2, 1, 0, 0],
            [-1, -3, 2, 1, 0, 0],
            [-1, 3, -4, 2, 1, 1],
            [-1, -1, 4, -5, -1, -1],
        ]
        return VStack(spacing: 2) {
            ForEach(layout.indices, id: \.self) { rowIndex in
                HStack(spacing: 2) {
                    ForEach(layout[rowIndex].indices, id: \.self) { column in
                        cell(layout[rowIndex][column], variant: rowIndex + column)
                    }
                }
            }
        }
    }

    private func cell(_ code: Int, variant: Int) -> some View {
        let size: CGFloat = 40
        return Group {
        switch code {
        case -1: LitterTileArt(size: size, variant: variant)
        case -2: ZStack { LitterTileArt(size: size, variant: variant); PawMarkArt().padding(size * 0.12) }
        case -3: ZStack { LitterTileArt(size: size, variant: variant); UnsureMarkArt().padding(size * 0.12) }
        case -4: ZStack { CleanTileArt(size: size); PoopHitArt().padding(1) }
        case -5: ZStack { CleanTileArt(size: size); PoopArt().padding(size * 0.1) }
        case 0: CleanTileArt(size: size)
        default: ZStack { CleanTileArt(size: size); NumberGlyph(count: code, size: size) }
        }
        }
        .frame(width: size, height: size)
    }

    private func row(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(palette.inkSecondary.color)
            HStack(alignment: .center, spacing: 8) { content() }
        }
    }
}
