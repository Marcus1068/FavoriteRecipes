import SwiftUI

/// The preparation as numbered steps.
struct RecipeReadingSteps: View {
    let steps: [String]

    var body: some View {
        Section {
            ForEach(steps.enumerated(), id: \.offset) { index, step in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(index + 1, format: .number)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                    Text(step)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(.stepProgress(index + 1, steps.count)))
                .accessibilityValue(Text(step))
                .accessibilityIdentifier("reading.step")
                .readingAnchor(.step(index))
            }
        } header: {
            Label(.instructions, systemImage: "list.number")
        }
    }
}
