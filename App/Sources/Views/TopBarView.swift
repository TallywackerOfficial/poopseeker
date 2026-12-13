import PoopsweeperCore
import SwiftUI

/// Poops remaining · new box · input mode · timer.
struct TopBarView: View {
    let model: GameViewModel
    @Environment(\.soundPlayer) private var sound

    var body: some View {
        HStack(spacing: 12) {
            Counter(value: model.game.poopsRemaining, label: "Poops remaining") { PoopArt() }

            Spacer()

            Button {
                sound?.play(.tap)
                withAnimation { model.newGame() }
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: 44, height: 44)
                    .background(Theme.litter, in: Circle())
            }
            .accessibilityLabel("New box")

            Button {
                sound?.play(.tap)
                model.toggleInputMode()
            } label: {
                Group {
                    if model.inputMode == .scoop {
                        Sprite(.scoop) { ScoopArt() }
                    } else {
                        PawArt(color: .white)
                    }
                }
                .padding(9)
                .frame(width: 44, height: 44)
                .background(model.inputMode == .mark ? Theme.mark : Theme.litter, in: Circle())
            }
            .accessibilityLabel(model.inputMode == .scoop ? "Tap mode: scoop" : "Tap mode: mark")
            .accessibilityHint("Switches what a tap does")

            Spacer()

            TimelineView(.periodic(from: .now, by: 1)) { context in
                Counter(value: Int(model.game.elapsed(at: context.date)), label: "Seconds") {
                    Image(systemName: "timer").font(.body.weight(.bold)).foregroundStyle(Theme.inkSecondary)
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .buttonStyle(.plain)
    }
}

private struct Counter<Icon: View>: View {
    let value: Int
    let label: String
    @ViewBuilder var icon: Icon

    var body: some View {
        HStack(spacing: 6) {
            icon
                .frame(width: 22, height: 22)
                .accessibilityHidden(true)
            Text(min(value, 999), format: .number)
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .font(.title3.weight(.bold))
        .fontDesign(.rounded)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .foregroundStyle(Theme.ink)
        .background(Theme.chip, in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label): \(value)")
    }
}
