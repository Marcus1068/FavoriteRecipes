import Foundation
import Observation
import SwiftData

/// Deletes recipes and remembers the most recent deletion so it can be undone.
/// Only the latest deletion is kept; a new one replaces it.
@MainActor
@Observable
final class UndoDeleteModel {
    /// The recipes removed by the latest deletion. Empty when there is nothing to undo.
    private(set) var deleted: [RecipeSnapshot] = []
    /// Changes with every deletion, so the banner can restart its timer.
    private(set) var deletionID = UUID()
    /// Shopping list entries of the deleted recipes, put back by an undo.
    private var removedFromShopping: [ShoppingRecipe] = []
    private let shopping: ShoppingStore?

    /// - Parameter shopping: The shopping list, which drops deleted recipes; `nil` leaves it alone.
    init(shopping: ShoppingStore? = nil) {
        self.shopping = shopping
    }

    var canUndo: Bool { !deleted.isEmpty }

    /// Removes the recipes from the store and offers to undo it.
    func delete(_ recipes: [Recipe], from context: ModelContext) {
        guard !recipes.isEmpty else { return }
        deleted = recipes.map(RecipeSnapshot.init)
        deletionID = UUID()
        removedFromShopping = shopping?.removeRecipes(withIDs: Set(recipes.map(\.id))) ?? []
        for recipe in recipes {
            context.delete(recipe)
        }
    }

    func delete(_ recipe: Recipe, from context: ModelContext) {
        delete([recipe], from: context)
    }

    /// Puts the recipes of the latest deletion back.
    func undo(in context: ModelContext) {
        for snapshot in deleted {
            context.insert(snapshot.makeRecipe())
        }
        deleted = []
        shopping?.restore(removedFromShopping)
        removedFromShopping = []
    }

    /// Forgets the latest deletion, e.g. when the banner times out.
    func dismiss() {
        deleted = []
        removedFromShopping = []
    }
}
