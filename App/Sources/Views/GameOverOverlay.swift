import SwiftUI

struct GameOverOverlay: View {
    let didWin: Bool
    let elapsed: TimeInterval
    let onPlayAgain: () -> Void
    let onMenu: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.25).ignoresSafeArea()

            VStack(spacing: 16) {
                Group {
                    if didWin {
                        LitterboxScene()
                    } else {
                        Sprite(.poopHit) { PoopHitArt() }
                    }
                }
                .frame(width: 96, height: 96)
                Text(didWin ? "Squeaky Clean!" : "Oops… Poop!")
                    .font(.title.weight(.heavy))
                    .fontDesign(.rounded)
                Text(didWin
                     ? "Box cleaned in \(Duration.seconds(elapsed).formatted(.time(pattern: .minuteSecond)))."
                     : "You scooped a surprise. Better luck next box.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)

                VStack(spacing: 10) {
                    Button(action: onPlayAgain) {
                        Label("New Box", systemImage: "arrow.counterclockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)

                    Button(action: onMenu) {
                        Text("Main Menu").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }
                .controlSize(.large)
            }
            .padding(24)
            .frame(maxWidth: 340)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24))
            .padding()
        }
        .accessibilityAddTraits(.isModal)
    }
}

#if DEBUG
#Preview("Won") {
    GameOverOverlay(didWin: true, elapsed: 83, onPlayAgain: {}, onMenu: {})
}

#Preview("Lost") {
    GameOverOverlay(didWin: false, elapsed: 12, onPlayAgain: {}, onMenu: {})
}
#endif
