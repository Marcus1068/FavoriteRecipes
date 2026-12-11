import SwiftUI

/// The row at the top of the shopping list for typing in items by hand.
/// It stays ready after each item, so several can be typed one after another.
struct ShoppingAddItemField: View {
    let onAdd: (String) -> Void
    /// Focuses the field when it appears, after "Add Item" on the empty list.
    var focusesOnAppear = false

    @State private var text = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        Label {
            TextField(.shoppingAddItem, text: $text, prompt: Text(.shoppingAddItemPrompt))
                .focused($isFocused)
                .submitLabel(.next)
                .onSubmit(add)
                .accessibilityIdentifier("shopping.addItemField")
        } icon: {
            Image(systemName: "plus.circle")
                .foregroundStyle(.tint)
                .accessibilityHidden(true)
        }
        .onAppear {
            if focusesOnAppear { isFocused = true }
        }
    }

    private func add() {
        onAdd(text)
        text = ""
        // Return would otherwise end editing; keep the field ready for the next item.
        isFocused = true
    }
}
