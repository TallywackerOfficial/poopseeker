import PoopsweeperCore
import SwiftUI

struct CustomBoxView: View {
    let onStart: (BoardConfiguration) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var rows = 12
    @State private var columns = 10
    @State private var poops = 20

    private var configuration: BoardConfiguration {
        .clamped(rows: rows, columns: columns, poopCount: poops)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Box size") {
                    Stepper("Rows: \(rows)", value: $rows, in: BoardConfiguration.rowRange)
                    Stepper("Columns: \(columns)", value: $columns, in: BoardConfiguration.columnRange)
                }
                Section {
                    Stepper(
                        "Poops: \(poops)",
                        value: $poops,
                        in: BoardConfiguration.minimumPoops...BoardConfiguration.maximumPoops(rows: rows, columns: columns)
                    )
                } footer: {
                    let percent = Double(configuration.poopCount) / Double(configuration.tileCount)
                    Text("\(percent.formatted(.percent.precision(.fractionLength(0)))) of the box is poop.")
                }
            }
            .onChange(of: rows) { clampPoops() }
            .onChange(of: columns) { clampPoops() }
            .navigationTitle("Custom Box")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Start") { onStart(configuration) }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func clampPoops() {
        poops = configuration.poopCount
    }
}
