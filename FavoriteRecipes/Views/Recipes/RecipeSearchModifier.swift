import SwiftUI

extension View {
    /// Adds the recipe search field, always visible below the title.
    ///
    /// The drawer placement is used on every device, including the iPhone Duo with its vertical
    /// toolbar: there, a search in the toolbar lost track of its close button (the field closed,
    /// but the filter stayed), while the drawer ends the search cleanly. The page scrolls on
    /// short screens (`RecipesPageLayout`), so the drawer never covers the category chips.
    func recipeSearchable(text: Binding<String>) -> some View {
        searchable(text: text, placement: .navigationBarDrawer(displayMode: .always),
                   prompt: Text(.searchPrompt))
    }
}
