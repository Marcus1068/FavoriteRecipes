import SwiftUI

/// The recipes screen's part in the menus: the View menu's search, sort order and category,
/// and links or recipe files dragged into the window.
private struct RecipesScreenCommandsModifier: ViewModifier {
    @Binding var filter: RecipeFilter
    var isSearchFocused: FocusState<Bool>.Binding

    @Environment(AppNavigation.self) private var navigation

    func body(content: Content) -> some View {
        // Only while this screen is the one shown, not behind the shopping list.
        let isShown = navigation.selectedTab == .recipes
        let screen = RecipesScreenCommands(
            focusSearch: { isSearchFocused.wrappedValue = true },
            isSearchFocused: isSearchFocused.wrappedValue
        )
        content
            .focusedSceneValue(\.recipeFilter, isShown ? $filter : nil)
            .focusedSceneValue(\.recipesScreen, isShown ? screen : nil)
            .dropDestination(for: URL.self) { urls, _ in
                guard let action = urls.lazy.compactMap(RecipeDrop.action(for:)).first else { return false }
                navigation.request(action)
                return true
            }
    }
}

extension View {
    /// See `RecipesScreenCommandsModifier`.
    func recipesScreenCommands(filter: Binding<RecipeFilter>, isSearchFocused: FocusState<Bool>.Binding) -> some View {
        modifier(RecipesScreenCommandsModifier(filter: filter, isSearchFocused: isSearchFocused))
    }
}
