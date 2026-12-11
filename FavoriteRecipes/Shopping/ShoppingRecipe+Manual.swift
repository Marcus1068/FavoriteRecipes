import Foundation

extension ShoppingRecipe {
    /// The id of the entry that holds the items typed in by hand. It is fixed, so all of them
    /// gather in one entry, on every device the list syncs to.
    static let manualID = UUID(uuid: (0xF0, 0x0D, 0, 0, 0, 0, 0x40, 0, 0x80, 0, 0, 0, 0, 0, 0, 0x01))

    /// Whether this entry holds the items typed in by hand rather than a recipe.
    var isManual: Bool { id == Self.manualID }

    /// An empty entry for items typed in by hand.
    static func manual() -> ShoppingRecipe {
        ShoppingRecipe(id: manualID, title: String(localized: .shoppingOwnItems), servings: nil, ingredients: [])
    }
}
