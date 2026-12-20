import Testing
@testable import FavoriteRecipes

struct ShoppingAisleSectionTests {

    private func item(_ name: String) -> ShoppingItem {
        ShoppingItem(id: ShoppingAisleClassifier.fold(name) + "|none", text: name)
    }

    @Test func groupsInTheOrderOfTheShop() {
        let items = ["Salz", "Milch", "Tomaten", "Küchenrolle", "Butter", "Zwiebeln"].map(item)
        let sections = ShoppingAisleSection.sections(for: items)

        #expect(sections.map(\.aisle) == [.produce, .dairy, .spices, .other])
        // Within an aisle the items keep the order they were added in.
        #expect(sections[0].items.map(\.text) == ["Tomaten", "Zwiebeln"])
        #expect(sections[1].items.map(\.text) == ["Milch", "Butter"])
    }

    @Test func noItemsGiveNoSections() {
        #expect(ShoppingAisleSection.sections(for: []).isEmpty)
    }

    @Test func theNameLeavesOutTheKindOfUnit() {
        #expect(ShoppingItem(id: "mehl|mass", text: "500 g Mehl").name == "mehl")
        #expect(ShoppingItem(id: "salz", text: "Salz").name == "salz")
    }
}
