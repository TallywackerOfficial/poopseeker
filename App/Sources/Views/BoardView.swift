import PoopsweeperCore
import SwiftUI

/// The litter box grid. Tiles shrink to fit the screen down to a minimum
/// touch-friendly size, then the box scrolls.
@MainActor
struct BoardView: View {
    let model: GameViewModel

    private let spacing: CGFloat = 2
    private let minimumTile: CGFloat = 30
    private let maximumTile: CGFloat = 56

    var body: some View {
        GeometryReader { proxy in
            let board = model.game.board
            let size = tileSize(for: proxy.size, rows: board.rows, columns: board.columns)
            ScrollView([.horizontal, .vertical]) {
                grid(board: board, tileSize: size)
                    .litterboxFrame()
                    .padding()
                    .frame(minWidth: proxy.size.width, minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private func grid(board: Board, tileSize: CGFloat) -> some View {
        VStack(spacing: spacing) {
            ForEach(0..<board.rows, id: \.self) { row in
                HStack(spacing: spacing) {
                    ForEach(0..<board.columns, id: \.self) { column in
                        let coordinate = Coordinate(row: row, column: column)
                        TileView(
                            appearance: model.game.appearance(at: coordinate),
                            size: tileSize,
                            variant: Self.litterVariant(row: row, column: column)
                        )
                            .gesture(
                                LongPressGesture(minimumDuration: 0.35)
                                    .exclusively(before: TapGesture())
                                    .onEnded { value in
                                        switch value {
                                        case .first: model.longPress(coordinate)
                                        case .second: model.tap(coordinate)
                                        }
                                    }
                            )
                            .accessibilityAction(named: "Scoop") { model.primary(coordinate) }
                            .accessibilityAction(named: "Mark") { model.secondary(coordinate) }
                            .accessibilityLabel("Row \(row + 1), column \(column + 1)")
                    }
                }
            }
        }
    }

    /// A stable, scattered texture choice per tile (no visible stripes or checkerboard).
    static func litterVariant(row: Int, column: Int) -> Int {
        // Small integer hash (multiply-xorshift) so neighbors look random but stay stable.
        var hash = UInt32(truncatingIfNeeded: row) &* 0x9E37_79B1 ^ UInt32(truncatingIfNeeded: column) &* 0x85EB_CA77
        hash ^= hash >> 15
        hash &*= 0x2C1B_3C6D
        hash ^= hash >> 12
        return Int(hash % 4)
    }

    private func tileSize(for available: CGSize, rows: Int, columns: Int) -> CGFloat {
        let inset: CGFloat = 64 // outer padding + litterbox rim and floor
        let width = (available.width - inset - spacing * CGFloat(columns - 1)) / CGFloat(columns)
        let height = (available.height - inset - spacing * CGFloat(rows - 1)) / CGFloat(rows)
        return min(max(min(width, height), minimumTile), maximumTile).rounded(.down)
    }
}
