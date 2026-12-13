import PoopsweeperCore
import SwiftUI

/// Poops remaining · new box · input mode · timer.
struct TopBarView: View {
    let model: GameViewModel

    var body: some View {
        HStack(spacing: 12) {
            Counter(symbol: "💩", value: model.game.poopsRemaining, label: "Poops remaining")

            Spacer()

            Button {
                withAnimation { model.newGame() }
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.title3.weight(.semibold))
                    .frame(width: 44, height: 44)
                    .background(Theme.litter, in: Circle())
            }
            .accessibilityLabel("New box")

            Button {
                model.toggleInputMode()
            } label: {
                Image(systemName: model.inputMode == .scoop ? "hand.point.up.left.fill" : "pawprint.fill")
                    .font(.title3.weight(.semibold))
                    .frame(width: 44, height: 44)
                    .foregroundStyle(model.inputMode == .mark ? Color.white : Color.primary)
                    .background(model.inputMode == .mark ? Theme.mark : Theme.litter, in: Circle())
            }
            .accessibilityLabel(model.inputMode == .scoop ? "Tap mode: scoop" : "Tap mode: mark")
            .accessibilityHint("Switches what a tap does")

            Spacer()

            TimelineView(.periodic(from: .now, by: 1)) { context in
                Counter(symbol: "⏱️", value: Int(model.game.elapsed(at: context.date)), label: "Seconds")
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .buttonStyle(.plain)
    }
}

private struct Counter: View {
    let symbol: String
    let value: Int
    let label: String

    var body: some View {
        HStack(spacing: 6) {
            Text(symbol).accessibilityHidden(true)
            Text(min(value, 999), format: .number)
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .font(.title3.weight(.bold))
        .fontDesign(.rounded)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Theme.litterHighlight, in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label): \(value)")
    }
}
