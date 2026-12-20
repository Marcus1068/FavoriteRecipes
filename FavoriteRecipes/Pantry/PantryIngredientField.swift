import SwiftUI

/// The row for typing in what is at home. It stays ready after each ingredient.
struct PantryIngredientField: View {
    let onAdd: (String) -> Void

    @State private var text = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        Label {
            TextField(.whatCanICookAdd, text: $text, prompt: Text(.whatCanICookAddPrompt))
                .focused($isFocused)
                .submitLabel(.next)
                .onSubmit(add)
                .accessibilityIdentifier("whatCanICook.addField")
        } icon: {
            Image(systemName: "plus.circle")
                .foregroundStyle(.tint)
                .accessibilityHidden(true)
        }
    }

    private func add() {
        onAdd(text)
        text = ""
        isFocused = true
    }
}
