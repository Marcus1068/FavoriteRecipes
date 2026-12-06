import SwiftUI

/// Switching between recipes and shopping, search, sort order and category in the View menu.
struct ViewMenuCommands: Commands {
    let navigation: AppNavigation

    @FocusedBinding(\.recipeFilter) private var filter
    @AppStorage(RecipeLayout.storageKey) private var layout = RecipeLayout.carousel
    @FocusedValue(\.recipesScreen) private var screen

    var body: some Commands {
        CommandGroup(before: .toolbar) {
            Button(.recipes, systemImage: "fork.knife") { navigation.selectedTab = .recipes }
                .keyboardShortcut("1")
            Button(.shopping, systemImage: "cart") { navigation.selectedTab = .shopping }
                .keyboardShortcut("2")

            Divider()

            if RecipeLayout.isGridAvailable {
                Picker(.recipeLayout, selection: $layout) {
                    ForEach(RecipeLayout.allCases) { layout in
                        Label(layout.localizedName, systemImage: layout.systemImage).tag(layout)
                    }
                }
                .pickerStyle(.inline)
                Divider()
            }

            Button(.searchMenu, systemImage: "magnifyingglass") { screen?.focusSearch() }
                .keyboardShortcut("f")
                .disabled(screen == nil)

            Picker(.sortBy, selection: sortBinding) {
                ForEach(RecipeSort.allCases) { sort in
                    Text(sort.localizedName).tag(sort)
                }
            }
            .disabled(filter == nil)

            Picker(.category, selection: categoryBinding) {
                Text(.all).tag(RecipeCategory?.none)
                ForEach(RecipeCategory.allCases) { category in
                    Text(verbatim: "\(category.icon) \(String(localized: category.localizedName))")
                        .tag(RecipeCategory?.some(category))
                }
            }
            .disabled(filter == nil)

            Divider()
        }
    }

    private var sortBinding: Binding<RecipeSort> {
        Binding(get: { filter?.sort ?? .newest }, set: { filter?.sort = $0 })
    }

    private var categoryBinding: Binding<RecipeCategory?> {
        Binding(get: { filter?.category }, set: { filter?.category = $0 })
    }
}
