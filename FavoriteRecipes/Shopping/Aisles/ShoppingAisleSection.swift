import Foundation

/// The items of one supermarket aisle on the shopping list.
nonisolated struct ShoppingAisleSection: Identifiable, Equatable {
    let aisle: ShoppingAisle
    let items: [ShoppingItem]

    var id: ShoppingAisle { aisle }

    /// Groups the items by aisle, in the order the shop is walked through. Within an aisle the items
    /// keep their order, and aisles without items are left out.
    static func sections(for items: [ShoppingItem]) -> [ShoppingAisleSection] {
        let grouped = Dictionary(grouping: items) { ShoppingAisleClassifier.aisle(for: $0.name) }
        return ShoppingAisle.allCases.compactMap { aisle in
            grouped[aisle].map { ShoppingAisleSection(aisle: aisle, items: $0) }
        }
    }
}
