import Foundation

/// Turns the model's answer into candidates, and the chosen candidates into a shopping list entry.
enum GroceryCandidateList {

    /// Candidates from the recognized names, without empty names and without the same food twice.
    static func candidates(from names: [String]) -> [GroceryCandidate] {
        var seen = Set<String>()
        var result: [GroceryCandidate] = []
        for name in names {
            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty, seen.insert(trimmed.lowercased()).inserted else { continue }
            result.append(GroceryCandidate(name: trimmed))
        }
        return result
    }

    /// The selected candidates as an entry for the shopping list; `nil` when none is selected.
    static func shoppingRecipe(
        from candidates: [GroceryCandidate], title: String, id: UUID = UUID()
    ) -> ShoppingRecipe? {
        let lines = candidates.filter(\.isSelected).compactMap(\.shoppingLine)
        guard !lines.isEmpty else { return nil }
        let ingredients = lines.map { IngredientParser.parse($0) }
        return ShoppingRecipe(id: id, title: title, servings: nil, ingredients: ingredients)
    }

    /// The entry's title, such as "Photo of Dec 8, 2026".
    static func title(for date: Date) -> String {
        String(localized: .photoShoppingEntryTitle(date.formatted(date: .abbreviated, time: .omitted)))
    }
}
