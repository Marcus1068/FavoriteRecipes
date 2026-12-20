import Foundation

/// Finds the recipes that can be cooked with what the person has, those with the fewest missing
/// ingredients first.
///
/// An ingredient counts as there when one of the person's words matches one of its words, also in
/// a compound ("Tomaten" for "Kirschtomaten") or with a plural ending ("Ei" for "Eier"). Salt, pepper,
/// oil and water are always there, because almost every kitchen has them.
enum PantryMatcher {

    /// The recipes that use at least one of the ingredients, best first.
    static func matches(for available: [String], in recipes: [PantryRecipe]) -> [PantryMatch] {
        let wanted = available.compactMap { keyWord(of: $0) }
        guard !wanted.isEmpty else { return [] }

        let matches = recipes.compactMap { recipe -> PantryMatch? in
            var availableCount = 0
            var missing: [Ingredient] = []
            for ingredient in recipe.ingredients where !isBasic(ingredient) {
                if covers(wanted, ingredient) {
                    availableCount += 1
                } else {
                    missing.append(ingredient)
                }
            }
            guard availableCount > 0 else { return nil }
            return PantryMatch(recipe: recipe, availableCount: availableCount, missing: missing)
        }
        return matches.sorted { lhs, rhs in
            if lhs.missing.count != rhs.missing.count { return lhs.missing.count < rhs.missing.count }
            if lhs.availableCount != rhs.availableCount { return lhs.availableCount > rhs.availableCount }
            return lhs.recipe.title.localizedStandardCompare(rhs.recipe.title) == .orderedAscending
        }
    }

    /// The ingredient's name without preparation notes, as written ("Knoblauch, gehackt" is "Knoblauch").
    static func displayName(of ingredient: Ingredient) -> String {
        var name = ingredient.name
        if let cut = name.firstIndex(where: { $0 == "," || $0 == "(" }) {
            name = String(name[..<cut])
        }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? ingredient.name : trimmed
    }

    // MARK: - Matching

    /// The word that names what the person has: the longest one, so "rote Zwiebeln" is about onions.
    private static func keyWord(of text: String) -> String? {
        words(in: text).max { $0.count < $1.count }
    }

    private static func covers(_ wanted: [String], _ ingredient: Ingredient) -> Bool {
        let ingredientWords = words(in: ingredient.shoppingKey)
        return wanted.contains { word in
            ingredientWords.contains { matches(word, $0) || matches($0, word) }
        }
    }

    /// True when `part` is `word`, or ends it with at most a two-letter ending. Short words of up
    /// to three letters must start the word, so "Ei" finds "Eier" but not "Brei".
    private static func matches(_ part: String, _ word: String) -> Bool {
        guard let range = word.range(of: part, options: .backwards) else { return false }
        let leading = word.distance(from: word.startIndex, to: range.lowerBound)
        let trailing = word.distance(from: range.upperBound, to: word.endIndex)
        return trailing <= 2 && (part.count > 3 || leading == 0)
    }

    private static func isBasic(_ ingredient: Ingredient) -> Bool {
        words(in: ingredient.shoppingKey).contains { basics.contains($0) }
    }

    private static func words(in text: String) -> [String] {
        ShoppingAisleClassifier.fold(text).split { !$0.isLetter }.map(String.init)
    }

    /// Salt, pepper, oil and water in the five languages of the app.
    private static let basics: Set<String> = Set([
        "Salz", "Meersalz", "Pfeffer", "Wasser",
        "Öl", "Olivenöl", "Rapsöl", "Sonnenblumenöl", "Pflanzenöl", "Speiseöl", "Bratöl",
        "salt", "pepper", "water", "oil",
        "sal", "pimienta", "agua", "aceite",
        "sale", "pepe", "acqua", "olio",
        "sel", "poivre", "eau", "huile"
    ].map(ShoppingAisleClassifier.fold))
}
