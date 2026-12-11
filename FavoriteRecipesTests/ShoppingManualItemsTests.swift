import Foundation
import Testing
@testable import FavoriteRecipes

@MainActor
struct ShoppingManualItemsTests {
    private func makeStore() -> (ShoppingStore, UserDefaults) {
        let suite = UUID().uuidString
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        defaults.removePersistentDomain(forName: suite)
        return (ShoppingStore(defaults: defaults), defaults)
    }

    private func recipe(_ lines: String) -> ShoppingRecipe {
        ShoppingRecipe(id: UUID(), title: "Cake", servings: nil, ingredients: IngredientParser.parseLines(lines))
    }

    private func item(_ store: ShoppingStore, containing text: String) throws -> ShoppingItem {
        try #require(store.items.first { $0.text.localizedStandardContains(text) })
    }

    @Test func typedItemsGatherInOneEntry() {
        let (store, _) = makeStore()
        store.addManualItem("Milk")
        store.addManualItem("  2 lemons ")
        #expect(store.recipes.count == 1)
        #expect(store.recipes.first?.isManual == true)
        #expect(store.items.count == 2)
        #expect(store.lastAddedTitle == nil)
    }

    @Test func blankTextAddsNothing() {
        let (store, _) = makeStore()
        store.addManualItem("   ")
        #expect(store.isEmpty)
    }

    @Test func amountsAddUpWithRecipes() throws {
        let (store, _) = makeStore()
        store.add(recipe("100 g butter"))
        store.addManualItem("200 g butter")
        #expect(store.items.count == 1)
        let butter = try item(store, containing: "butter")
        #expect(butter.text.contains("300"))
        #expect(!store.isManualOnly(butter))
    }

    @Test func onlyTypedItemsCanBeRemovedOnTheirOwn() throws {
        let (store, _) = makeStore()
        store.add(recipe("4 eggs"))
        store.addManualItem("Milk")
        let milk = try item(store, containing: "milk")
        let eggs = try item(store, containing: "egg")
        #expect(store.isManualOnly(milk))
        #expect(!store.isManualOnly(eggs))

        store.toggle(milk)
        store.removeManualItem(milk)
        #expect(store.items.map(\.id) == [eggs.id])
        #expect(store.checkedIDs.isEmpty)
        // The empty entry for typed items goes away with its last item.
        #expect(!store.recipes.contains { $0.isManual })
    }

    @Test func typedItemsAreSaved() {
        let (store, defaults) = makeStore()
        store.addManualItem("Bread")
        let reopened = ShoppingStore(defaults: defaults)
        #expect(reopened.items.count == 1)
        #expect(reopened.recipes.first?.isManual == true)
    }

    @Test func clearingCheckedRemovesTypedItems() throws {
        let (store, _) = makeStore()
        store.addManualItem("Bread")
        store.toggle(try item(store, containing: "bread"))
        store.clearChecked()
        #expect(store.isEmpty)
    }
}
