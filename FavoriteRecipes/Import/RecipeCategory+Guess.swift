import Foundation

extension RecipeCategory {
    /// Keywords that suggest a category, checked in order. The newer categories also list
    /// Spanish, Italian and French words.
    /// More specific categories come first so "vegan cake" becomes cake, not vegan, and
    /// breakfast comes before cake so "pancake" and "Pfannkuchen" are breakfast.
    private static let keywords: [(RecipeCategory, [String])] = [
        (.drinks, ["drink", "cocktail", "smoothie", "lemonade", "punch", "getränk", "saft", "limonade", "bowle"]),
        (.breakfast, ["breakfast", "brunch", "frühstück", "pancake", "pfannkuchen", "porridge", "oatmeal",
                      "müsli", "muesli", "granola", "omelet", "rührei", "scrambled egg", "french toast",
                      "pain perdu", "waffle", "waffel", "tortitas", "desayuno", "colazione", "petit-déjeuner",
                      "petit déjeuner"]),
        (.cookies, ["cookie", "biscuit", "keks", "plätzchen", "cracker"]),
        (.cake, ["cake", "torte", "kuchen", "muffin", "cupcake", "brownie", "cheesecake", "tarte"]),
        (.dessert, ["dessert", "nachtisch", "nachspeise", "pudding", "mousse", "tiramisu", "tiramisù", "tiramisú",
                    "panna cotta", "ice cream", "speiseeis", "sorbet", "parfait", "crème brûlée", "creme brulee",
                    "crumble", "kompott", "postre", "helado", "gelato", "dolce", "dolci"]),
        (.bread, ["bread", "brot", "brötchen", "baguette", "focaccia", "ciabatta", "bagel", "brioche",
                  "hefezopf", "sourdough", "sauerteig", "pan de molde", "pan casero", "pane ", "pain "]),
        (.salad, ["salad", "salat", "ensalada", "insalata", "salade"]),
        (.soup, ["soup", "stew", "chowder", "broth", "suppe", "eintopf", "brühe", "ramen"]),
        (.noodles, ["pasta", "noodle", "spaghetti", "lasagna", "lasagne", "nudel", "penne", "tagliatelle",
                    "risotto", "pad thai", "spätzle"]),
        (.fish, ["fish", "salmon", "tuna", "shrimp", "prawn", "seafood", "fisch", "lachs", "thunfisch",
                 "garnele", "meeresfrüchte", "sea bass", "dorade"]),
        (.vegan, ["vegan"]),
        (.vegetarian, ["vegetarian", "vegetarisch", "veggie"]),
        (.meat, ["beef", "pork", "chicken", "lamb", "steak", "bacon", "sausage", "rindfleisch", "rinder", "schwein",
                 "hähnchen",
                 "huhn", "lamm", "wurst", "hackfleisch", "fleisch", "meat", "turkey", "puten"])
    ]

    /// Best guess from category hints first, then the recipe name. Nil if nothing matches.
    static func guess(hints: [String], name: String) -> RecipeCategory? {
        for text in [hints.joined(separator: " "), name] {
            let lowered = text.lowercased()
            if let match = keywords.first(where: { _, words in words.contains { lowered.contains($0) } }) {
                return match.0
            }
        }
        return nil
    }
}
