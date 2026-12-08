import SwiftUI

/// One recognized food: whether it goes on the list, its name and how many.
struct GroceryCandidateRow: View {
    @Binding var candidate: GroceryCandidate

    var body: some View {
        HStack {
            Button(.photoShoppingInclude,
                   systemImage: candidate.isSelected ? "checkmark.circle.fill" : "circle") {
                candidate.isSelected.toggle()
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.plain)
            .font(.title2)
            .foregroundStyle(candidate.isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
            .accessibilityAddTraits(candidate.isSelected ? .isSelected : [])
            .accessibilityIdentifier("photoShopping.include")

            TextField(.photoShoppingItemName, text: $candidate.name)
                .foregroundStyle(candidate.isSelected ? .primary : .secondary)

            Stepper(value: $candidate.count, in: 0...99) {
                Text(verbatim: candidate.count > 0 ? candidate.count.formatted() : "–")
                    .monospacedDigit()
            }
            .fixedSize()
            .accessibilityLabel(Text(.photoShoppingCount))
        }
    }
}
