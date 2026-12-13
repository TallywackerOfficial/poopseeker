import SwiftUI

// Sprite views: original, placeholder-quality vector art drawn with SwiftUI shapes.
// Each sprite fills a square frame; colors come from `Palette` so light/dark mode just works.
// To swap in commissioned art, see `SpriteSlot` (asset-catalog overrides).

// MARK: - Tiles

/// Untouched litter: a sandy, slightly domed tile with grains.
struct LitterTileArt: View {
    var size: CGFloat
    var variant = 0
    @ArtPalette private var palette

    var body: some View {
        let corner = size * 0.2
        let shape = RoundedRectangle(cornerRadius: corner, style: .continuous)
        ZStack {
            shape.fill(LinearGradient(
                colors: [palette.litterTop.color, palette.litterBottom.color],
                startPoint: .top,
                endPoint: .bottom
            ))
            LitterSpeckles(variant: variant)
                .fill(palette.litterSpeck.color.opacity(0.6))
                .padding(size * 0.06)
            // Soft top highlight sells the "mound of litter" look.
            shape
                .inset(by: size * 0.08)
                .trim(from: 0.55, to: 0.95)
                .stroke(Color.white.opacity(0.35), style: StrokeStyle(lineWidth: max(1, size * 0.05), lineCap: .round))
            shape.strokeBorder(palette.litterEdge.color, lineWidth: max(1, size * 0.04))
        }
        .frame(width: size, height: size)
    }
}

/// A scooped, clean spot: the smooth tray floor.
struct CleanTileArt: View {
    var size: CGFloat
    @ArtPalette private var palette

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.2, style: .continuous)
        ZStack {
            shape.fill(palette.tray.color)
            shape.strokeBorder(palette.trayEdge.color, lineWidth: max(1, size * 0.04))
        }
        .frame(width: size, height: size)
    }
}

/// A count of neighboring poops (1…8), in an accessible per-number color.
struct NumberGlyph: View {
    var count: Int
    var size: CGFloat
    @ArtPalette private var palette

    var body: some View {
        Text(verbatim: "\(count)")
            .font(.system(size: size * 0.62, weight: .heavy, design: .rounded))
            .foregroundStyle(palette.number(count).color)
            .accessibilityHidden(true)
    }
}

// MARK: - Poop

/// The poop. `mood` changes its face: content normally, startled when stepped in.
struct PoopArt: View {
    enum Mood { case content, startled }

    var mood: Mood = .content
    @ArtPalette private var palette

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let line = max(1, side * 0.045)
            ZStack {
                PoopShape().fill(LinearGradient(
                    colors: [palette.poopHighlight.color, palette.poopBody.color, palette.poopShade.color],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                PoopCreases()
                    .stroke(palette.poopShade.color, style: StrokeStyle(lineWidth: line * 0.8, lineCap: .round))
                highlights.fill(Color.white.opacity(0.28))
                face(line: line)
            }
            .frame(width: side, height: side)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private var highlights: some Shape {
        UnitEllipses(boxes: [
            (0.22, 0.74, 0.12, 0.06, -20),
            (0.26, 0.52, 0.09, 0.05, -20),
            (0.39, 0.32, 0.07, 0.045, -20),
        ])
    }

    @ViewBuilder
    private func face(line: CGFloat) -> some View {
        UnitEllipses(boxes: [(0.33, 0.66, 0.11, 0.06, 0), (0.67, 0.66, 0.11, 0.06, 0)])
            .fill(palette.blush.color.opacity(0.85))
        switch mood {
        case .content:
            // Happy closed eyes and a small smile.
            UnitArcs(arcs: [
                (0.41, 0.59, 0.09, 0.08, 200, 340),
                (0.59, 0.59, 0.09, 0.08, 200, 340),
                (0.50, 0.66, 0.10, 0.07, 20, 160),
            ])
            .stroke(palette.face.color, style: StrokeStyle(lineWidth: line, lineCap: .round))
        case .startled:
            UnitEllipses(boxes: [(0.41, 0.58, 0.08, 0.09, 0), (0.59, 0.58, 0.08, 0.09, 0), (0.50, 0.69, 0.07, 0.08, 0)])
                .fill(palette.face.color)
            UnitEllipses(boxes: [(0.425, 0.565, 0.025, 0.025, 0), (0.605, 0.565, 0.025, 0.025, 0)])
                .fill(Color.white)
        }
    }
}

/// The stepped-in poop: a startled poop on a bright splat.
struct PoopHitArt: View {
    @ArtPalette private var palette

    var body: some View {
        ZStack {
            SplatShape().fill(palette.splat.color)
            SplatShape().stroke(palette.splatEdge.color, lineWidth: 1.5)
            PoopArt(mood: .startled).padding(6)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

// MARK: - Marks

/// A round sticker that marks sit on, so marks stay legible on litter in both color schemes.
private struct MarkBadge<Content: View>: View {
    @ViewBuilder var content: Content
    @ArtPalette private var palette

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            ZStack {
                Circle().fill(palette.badge.color)
                Circle().strokeBorder(palette.litterEdge.color, lineWidth: max(1, side * 0.06))
                content.padding(side * 0.2)
            }
            .frame(width: side, height: side)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

/// "I think there's a poop here": a paw-print sticker.
struct PawMarkArt: View {
    @ArtPalette private var palette

    var body: some View {
        MarkBadge { PawShape().fill(palette.paw.color) }
    }
}

/// "Not sure": a question-mark sticker.
struct UnsureMarkArt: View {
    @ArtPalette private var palette

    var body: some View {
        MarkBadge {
            GeometryReader { proxy in
                Text(verbatim: "?")
                    .font(.system(size: proxy.size.height * 1.1, weight: .heavy, design: .rounded))
                    .foregroundStyle(palette.unsure.color)
                    .frame(width: proxy.size.width, height: proxy.size.height)
            }
        }
    }
}

/// A paw mark on a spot that had no poop (shown after a loss).
struct WrongMarkArt: View {
    @ArtPalette private var palette

    var body: some View {
        MarkBadge {
            GeometryReader { proxy in
                let side = min(proxy.size.width, proxy.size.height)
                ZStack {
                    PawShape().fill(palette.paw.color.opacity(0.35))
                    CrossShape().stroke(
                        palette.wrong.color,
                        style: StrokeStyle(lineWidth: max(1.5, side * 0.2), lineCap: .round)
                    )
                }
            }
        }
    }
}

private struct CrossShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: rect.unit(0.1, 0.1))
        path.addLine(to: rect.unit(0.9, 0.9))
        path.move(to: rect.unit(0.9, 0.1))
        path.addLine(to: rect.unit(0.1, 0.9))
        return path
    }
}

// MARK: - Props

/// The litter scoop: a sunny yellow slotted scoop.
struct ScoopArt: View {
    @ArtPalette private var palette

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            ZStack {
                ScoopShape().fill(palette.scoop.color, style: FillStyle(eoFill: true))
                ScoopShape().stroke(palette.scoopEdge.color, style: StrokeStyle(lineWidth: max(1, side * 0.03), lineJoin: .round))
            }
            .frame(width: side, height: side)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

/// A plain paw print (no badge), for menu and toolbar icons.
struct PawArt: View {
    var color: Color?
    @ArtPalette private var palette

    var body: some View {
        PawShape()
            .fill(color ?? palette.paw.color)
            .aspectRatio(1, contentMode: .fit)
            .accessibilityHidden(true)
    }
}

// MARK: - Board frame

/// Wraps the board in a plastic litter tub: a teal rim around a sandy floor.
struct LitterboxFrame: ViewModifier {
    @ArtPalette private var palette

    func body(content: Content) -> some View {
        content
            .padding(6)
            .background(palette.boxFloor.color, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .padding(10)
            .background {
                let rim = RoundedRectangle(cornerRadius: 22, style: .continuous)
                rim.fill(LinearGradient(
                    colors: [palette.rimTop.color, palette.rimBottom.color],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .overlay(rim.inset(by: 3).stroke(palette.rimHighlight.color.opacity(0.7), lineWidth: 2))
                .shadow(color: .black.opacity(0.18), radius: 8, y: 4)
            }
    }
}

extension View {
    func litterboxFrame() -> some View { modifier(LitterboxFrame()) }
}

// MARK: - Small shape helpers

/// Several (optionally rotated) ellipses, given as (centerX, centerY, width, height, degrees) in unit space.
struct UnitEllipses: Shape {
    var boxes: [(CGFloat, CGFloat, CGFloat, CGFloat, Double)]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for (x, y, width, height, degrees) in boxes {
            path.addEllipse(in: rect.unitBox(x, y, width, height), rotation: .degrees(degrees))
        }
        return path
    }
}

/// Several ellipse arcs, given as (centerX, centerY, width, height, startDegrees, endDegrees) in unit space.
struct UnitArcs: Shape {
    var arcs: [(CGFloat, CGFloat, CGFloat, CGFloat, Double, Double)]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for (x, y, width, height, start, end) in arcs {
            path.addPath(.ellipseArc(in: rect.unitBox(x, y, width, height), from: start, to: end))
        }
        return path
    }
}
