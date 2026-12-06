import SwiftUI

/// Category picker.
struct RecipeCategorySection: View {
    @Bindable var recipe: Recipe

    var body: some View {
        Section {
            Picker(.category, selection: $recipe.category) {
                ForEach(RecipeCategory.allCases) { cat in
                    #if targetEnvironment(macCatalyst)
                    // A pop-up menu shows only the first view of a row, so icon and name are one text.
                    Text(verbatim: "\(cat.icon) \(String(localized: cat.localizedName))")
                        .tag(cat)
                    #else
                    HStack {
                        Text(cat.icon)
                            .accessibilityHidden(true)
                        Text(cat.localizedName)
                    }
                    .tag(cat)
                    #endif
                }
            }
            #if targetEnvironment(macCatalyst)
            // A pop-up menu, as Mac forms have.
            .pickerStyle(.menu)
            #else
            .pickerStyle(.navigationLink)
            #endif
        } header: {
            Label(.category, systemImage: "tag.fill")
        }
    }
}
