import SwiftUI

/// One merged shopping item with a checkbox. Items typed in by hand have an orange checkbox and a
/// pencil, so they stand out from the ingredients of the recipes; VoiceOver says so too.
struct ShoppingItemRow: View {
    let item: ShoppingItem
    let isChecked: Bool
    /// Typed in by hand only, not also from a recipe.
    var isOwnItem = false
    let onToggle: () -> Void

    /// The colour of the checkbox: always orange for own items, otherwise the accent colour once checked.
    private var checkboxStyle: Color {
        if isOwnItem { return .orange }
        return isChecked ? .accentColor : .secondary
    }

    var body: some View {
        Button(action: onToggle) {
            Label {
                HStack(spacing: 6) {
                    Text(item.text)
                        .strikethrough(isChecked)
                        .foregroundStyle(isChecked ? .secondary : .primary)
                    if isOwnItem {
                        Image(systemName: "pencil")
                            .font(.caption)
                            .foregroundStyle(.orange)
                            .accessibilityHidden(true)
                    }
                }
            } icon: {
                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(checkboxStyle)
                    .accessibilityHidden(true)
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(isOwnItem ? "shoppingOwnItem" : "shoppingItem")
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(isChecked ? Text(.ingredientReady) : Text(verbatim: ""))
        .accessibilityAddTraits(isChecked ? .isSelected : [])
    }

    private var accessibilityLabel: String {
        isOwnItem ? "\(item.text), \(String(localized: .shoppingOwnItem))" : item.text
    }
}
