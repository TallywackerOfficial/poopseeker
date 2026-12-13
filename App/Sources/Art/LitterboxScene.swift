import SwiftUI

/// The Poopsweeper mascot scene: a litter tub with a content little poop peeking out
/// and a scoop leaning in. Used for the menu header and rendered into the app icon
/// by `Tools/ArtRenderer`.
struct LitterboxScene: View {
    var showsSparkles = true
    @ArtPalette private var palette

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            ZStack(alignment: .topLeading) {
                // Back of the litter, the poop and the scoop all sit "inside" the tub,
                // so they are drawn before the rim and tub front.
                piece(Ellipse().fill(palette.litterBottom.color), side, 0.50, 0.56, 0.80, 0.20)
                piece(ScoopArt(), side, 0.72, 0.34, 0.50, 0.50)
                piece(PoopArt(), side, 0.42, 0.40, 0.40, 0.40)
                piece(Ellipse().fill(palette.litterTop.color), side, 0.38, 0.58, 0.46, 0.12)

                piece(
                    TubShape().fill(LinearGradient(
                        colors: [palette.rimTop.color, palette.rimBottom.color],
                        startPoint: .top,
                        endPoint: .bottom
                    )),
                    side, 0.50, 0.79, 0.90, 0.34
                )
                // Rim lip.
                piece(
                    Capsule().fill(palette.rimHighlight.color)
                        .overlay(Capsule().strokeBorder(palette.rimBottom.color, lineWidth: max(1, side * 0.012))),
                    side, 0.50, 0.625, 0.96, 0.075
                )
                // A paw print on the tub front.
                piece(PawArt(color: palette.rimHighlight.color.opacity(0.55)), side, 0.50, 0.80, 0.16, 0.16)

                if showsSparkles {
                    piece(SparkleShape().fill(palette.scoop.color), side, 0.14, 0.30, 0.10, 0.12)
                    piece(SparkleShape().fill(palette.rimHighlight.color), side, 0.22, 0.14, 0.06, 0.07)
                    piece(SparkleShape().fill(palette.scoop.color), side, 0.90, 0.10, 0.07, 0.08)
                }
            }
            .frame(width: side, height: side, alignment: .topLeading)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    /// Places a view by its center and size, in unit coordinates of the scene.
    private func piece(
        _ view: some View,
        _ side: CGFloat,
        _ centerX: CGFloat,
        _ centerY: CGFloat,
        _ width: CGFloat,
        _ height: CGFloat
    ) -> some View {
        view
            .frame(width: width * side, height: height * side)
            .offset(x: (centerX - width / 2) * side, y: (centerY - height / 2) * side)
    }
}

/// The app icon artwork (also exported to `Assets.xcassets/AppIcon.appiconset` by `Tools/ArtRenderer`).
/// Full-bleed and square: iOS applies the rounded mask itself.
struct AppIconArt: View {
    var body: some View {
        ZStack {
            RadialGradient(
                colors: [Color(.sRGB, red: 1.0, green: 0.94, blue: 0.82), Color(.sRGB, red: 0.97, green: 0.78, blue: 0.58)],
                center: .init(x: 0.5, y: 0.35),
                startRadius: 0,
                endRadius: 700
            )
            LitterboxScene()
                .padding(90)
                .offset(y: 30)
        }
        .frame(width: 1024, height: 1024)
        .environment(\.paletteOverride, .light)
    }
}
