import Foundation
import SwiftData
import Testing
@testable import FavoriteRecipes

/// The shopping list keeps up with recipes that are deleted, renamed or edited.
@MainActor
struct ShoppingFollowsRecipesTests {
    private func makeStore() -> ShoppingStore {
        let suite = UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return ShoppingStore(defaults: defaults)
    }

    private func makeContext() throws -> ModelContext {
        let container = try ModelContainer(
            for: Recipe.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        )
        return ModelContext(container)
    }

    private func pasta() -> Recipe {
        let recipe = Recipe(name: "Pasta", category: .noodles)
        recipe.ingredientsText = "400 g Spaghetti\n4 Eier"
        recipe.servings = 4
        return recipe
    }

    // MARK: - Deleting

    @Test func deletingARecipeTakesItOffTheListAndUndoPutsItBack() throws {
        let context = try makeContext()
        let store = makeStore()
        let recipe = pasta()
        context.insert(recipe)
        store.add(recipe.shoppingRecipe)
        store.add(ShoppingRecipe(id: UUID(), title: "Salat", servings: nil,
                                 ingredients: IngredientParser.parseLines("1 Gurke")))

        let model = UndoDeleteModel(shopping: store)
        model.delete(recipe, from: context)
        #expect(store.recipes.map(\.title) == ["Salat"])

        model.undo(in: context)
        #expect(Set(store.recipes.map(\.title)) == ["Salat", "Pasta"])
    }

    @Test func aDeletionThatTimesOutStaysOffTheList() throws {
        let context = try makeContext()
        let store = makeStore()
        let recipe = pasta()
        context.insert(recipe)
        store.add(recipe.shoppingRecipe)

        let model = UndoDeleteModel(shopping: store)
        model.delete(recipe, from: context)
        model.dismiss()
        model.undo(in: context)
        #expect(store.isEmpty)
    }

    // MARK: - Editing

    @Test func aRenamedRecipeIsRenamedOnTheList() {
        let store = makeStore()
        let recipe = pasta()
        store.add(recipe.shoppingRecipe)
        recipe.name = "Spaghetti Carbonara"
        store.update(from: recipe, previousServings: 4, ingredientsChanged: false)
        #expect(store.recipes.first?.title == "Spaghetti Carbonara")
    }

    @Test func recipesNotOnTheListAreLeftAlone() {
        let store = makeStore()
        let recipe = pasta()
        store.update(from: recipe, previousServings: 4, ingredientsChanged: true)
        #expect(store.isEmpty)
    }

    @Test func newIngredientsReplaceTheOldOnes() {
        let store = makeStore()
        let recipe = pasta()
        store.add(recipe.shoppingRecipe)
        recipe.ingredientsText = "500 g Penne"
        store.update(from: recipe, previousServings: 4, ingredientsChanged: true)
        #expect(store.items.map(\.text) == ["500 g Penne"])
    }

    @Test func anEntryAtTheRecipesServingsFollowsNewServings() {
        let entry = ShoppingRecipe(id: UUID(), title: "Pasta", servings: 4,
                                   ingredients: IngredientParser.parseLines("400 g Spaghetti"))
        let updated = entry.updated(title: "Pasta", ingredients: IngredientParser.parseLines("200 g Spaghetti"),
                                    servings: 2, previousServings: 4)
        #expect(updated.servings == 2)
        #expect(updated.ingredients.first?.amount == 200)
    }

    @Test func aScaledEntryKeepsItsServings() {
        // Added for 8 from a recipe for 4; the recipe is now written for 2.
        let entry = ShoppingRecipe(id: UUID(), title: "Pasta", servings: 8,
                                   ingredients: IngredientParser.parseLines("800 g Spaghetti"))
        let updated = entry.updated(title: "Pasta", ingredients: IngredientParser.parseLines("200 g Spaghetti"),
                                    servings: 2, previousServings: 4)
        #expect(updated.servings == 8)
        #expect(updated.ingredients.first?.amount == 800)
    }

    @Test func anEntryWhoseIngredientsWereRemovedLeavesTheList() {
        let store = makeStore()
        let recipe = pasta()
        store.add(recipe.shoppingRecipe)
        recipe.ingredientsText = ""
        store.update(from: recipe, previousServings: 4, ingredientsChanged: true)
        #expect(store.isEmpty)
    }

    // MARK: - Cancelling an edit

    @Test func cancellingPutsTheRecipeBack() {
        let recipe = pasta()
        recipe.recipeImageData = Data([1, 2])
        let original = RecipeSnapshot(recipe)
        #expect(original.hasSameEditableContent(as: recipe))

        recipe.name = "Changed"
        recipe.servings = 2
        recipe.tags = ["Quick"]
        recipe.recipeImageData = nil
        #expect(!original.hasSameEditableContent(as: recipe))

        original.restore(into: recipe)
        #expect(original.hasSameEditableContent(as: recipe))
        #expect(recipe.name == "Pasta" && recipe.servings == 4 && recipe.tags.isEmpty)
        #expect(recipe.recipeImageData == Data([1, 2]))
    }

    @Test func aDuplicateIsNotSavedUntilAdded() throws {
        let context = try makeContext()
        let recipe = pasta()
        context.insert(recipe)
        try context.save()
        let copy = recipe.duplicateDraft
        #expect(copy.id != recipe.id)
        #expect(copy.modelContext == nil)
        #expect(try context.fetchCount(FetchDescriptor<Recipe>()) == 1)
    }
}
