import SwiftData
import SwiftUI

/// "What Can I Cook?": the person lists what they have, typed in or from a photo, and sees their
/// recipes with the fewest missing ingredients first. Missing ingredients go on the shopping list.
struct WhatCanICookView: View {
    /// Opens a recipe once this sheet has closed.
    let onOpen: (UUID) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(ShoppingStore.self) private var shoppingStore
    @Query private var recipes: [Recipe]
    @State private var model = WhatCanICookModel()
    @State private var photoFlow = PhotoShoppingFlow()
    /// Parsed once when the sheet opens, not on every change.
    @State private var pantryRecipes: [PantryRecipe] = []

    private let recognizer = PhotoShopping.makeRecognizer()

    var body: some View {
        NavigationStack {
            List {
                Section {
                    PantryIngredientField(onAdd: model.add)
                    ForEach(model.ingredients, id: \.self) { ingredient in
                        Text(ingredient)
                    }
                    .onDelete(perform: model.remove(atOffsets:))
                    if model.isRecognizing {
                        Label {
                            Text(.photoShoppingRecognizing)
                        } icon: {
                            ProgressView()
                        }
                        .foregroundStyle(.secondary)
                    }
                } header: {
                    Text(.whatCanICookHave)
                } footer: {
                    Text(.whatCanICookBasics)
                }

                WhatCanICookResults(
                    hasIngredients: !model.ingredients.isEmpty,
                    matches: model.matches(in: pantryRecipes),
                    onOpen: open,
                    onAddMissing: addMissing
                )
            }
            .navigationTitle(.whatCanICookTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(.done) { dismiss() }
                }
                if recognizer != nil {
                    ToolbarItem(placement: .primaryAction) {
                        PhotoShoppingMenu(flow: photoFlow)
                    }
                }
                if !model.ingredients.isEmpty {
                    ToolbarItem(placement: .bottomBar) {
                        Button(.whatCanICookRemoveAll, role: .destructive, action: model.removeAll)
                    }
                }
            }
            .pantryPhoto(photoFlow) { data in
                guard let recognizer else { return }
                Task { await model.recognize(imageData: data, with: recognizer) }
            }
            .alert(Text(.photoShoppingNothingTitle), isPresented: $model.photoFoundNothing) {
                Button(.ok) {}
            }
            .task {
                pantryRecipes = recipes.compactMap { PantryRecipe($0) }
            }
        }
    }

    private func open(_ match: PantryMatch) {
        onOpen(match.recipe.id)
        dismiss()
    }

    /// Puts the missing ingredients on the shopping list, at the servings the recipe is written for.
    private func addMissing(_ match: PantryMatch) {
        shoppingStore.add(ShoppingRecipe(
            id: match.recipe.id, title: match.recipe.title,
            servings: match.recipe.servings, ingredients: match.missing
        ))
    }
}
