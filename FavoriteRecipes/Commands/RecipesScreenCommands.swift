import Foundation

/// What the View menu can do on the recipes screen of the key window.
struct RecipesScreenCommands {
    /// Puts the cursor into the search field.
    let focusSearch: () -> Void
    /// While the user types in the search field, commands like Delete (⌘⌫) must not act on recipes.
    let isSearchFocused: Bool
}
