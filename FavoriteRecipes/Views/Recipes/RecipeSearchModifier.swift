import SwiftUI

/// The recipe search field: always visible below the title, except where the system shows a
/// vertical toolbar (iPhone Duo).
///
/// With a vertical toolbar the navigation bar drawer does not make room for the search field,
/// so it covered the category chips below it. There the search becomes a button in the
/// navigation bar that expands into the field.
struct RecipeSearchModifier: ViewModifier {
    @Binding var text: String

    func body(content: Content) -> some View {
        if #available(iOS 27.1, *) {
            content.modifier(VerticalToolbarAwareSearch(text: $text))
        } else {
            content.searchable(text: $text, placement: .navigationBarDrawer(displayMode: .always),
                               prompt: Text(.searchPrompt))
        }
    }
}

@available(iOS 27.1, *)
private struct VerticalToolbarAwareSearch: ViewModifier {
    @Binding var text: String
    @Environment(\.toolbarVerticalEdge) private var toolbarVerticalEdge

    func body(content: Content) -> some View {
        if toolbarVerticalEdge == nil {
            content.searchable(text: $text, placement: .navigationBarDrawer(displayMode: .always),
                               prompt: Text(.searchPrompt))
        } else {
            content
                .searchable(text: $text, placement: .toolbar, prompt: Text(.searchPrompt))
                .searchToolbarBehavior(.minimize)
        }
    }
}

extension View {
    /// Adds the recipe search field; see `RecipeSearchModifier`.
    func recipeSearchable(text: Binding<String>) -> some View {
        modifier(RecipeSearchModifier(text: text))
    }
}
