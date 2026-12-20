import Foundation
import Testing
@testable import FavoriteRecipes

struct PantryMatcherTests {

    private func recipe(_ title: String, _ lines: String) -> PantryRecipe {
        PantryRecipe(id: UUID(), title: title, servings: 2, ingredients: IngredientParser.parseLines(lines))
    }

    private var pizza: PantryRecipe {
        recipe("Pizza", "500 g Mehl\n325 ml Wasser\n7 g Hefe\n10 g Salz\n200 g Kirschtomaten\n2 Burrata")
    }
    private var omelette: PantryRecipe {
        recipe("Omelett", "3 Eier\n1 EL Butter\nSalz\nPfeffer")
    }
    private var curry: PantryRecipe {
        recipe("Curry", "400 ml Kokosmilch\n2 Zwiebeln\n1 Knoblauchzehe")
    }

    @Test func fewestMissingComeFirst() {
        let matches = PantryMatcher.matches(for: ["Eier", "Butter", "Mehl"], in: [pizza, omelette, curry])

        #expect(matches.map(\.recipe.title) == ["Omelett", "Pizza"])
        #expect(matches[0].missing.isEmpty)
        #expect(matches[1].availableCount == 1)
        #expect(matches[1].missingNames == ["Hefe", "Kirschtomaten", "Burrata"])
    }

    @Test func basicsAlwaysCountAsThere() {
        // Salt, pepper and water are neither missing nor enough on their own to suggest a recipe.
        let matches = PantryMatcher.matches(for: ["Eier", "Butter"], in: [omelette])
        #expect(matches.first?.missing.isEmpty == true)
        #expect(PantryMatcher.matches(for: ["Salz"], in: [pizza, omelette]).isEmpty)
    }

    @Test func compoundsAndPluralsMatch() {
        let matches = PantryMatcher.matches(for: ["Tomaten", "Ei"], in: [pizza, omelette])
        #expect(Set(matches.map(\.recipe.title)) == ["Pizza", "Omelett"])
    }

    @Test func theLongestWordNamesTheIngredient() {
        // "rote Zwiebeln" is about onions, not about anything red.
        let matches = PantryMatcher.matches(for: ["rote Zwiebeln"], in: [curry])
        #expect(matches.first?.availableCount == 1)
    }

    @Test func shortWordsDoNotMatchInsideOthers() {
        let porridge = recipe("Brei", "200 g Haferbrei")
        #expect(PantryMatcher.matches(for: ["Ei"], in: [porridge]).isEmpty)
    }

    @Test func nothingEnteredGivesNoMatches() {
        #expect(PantryMatcher.matches(for: [], in: [pizza]).isEmpty)
        #expect(PantryMatcher.matches(for: ["  "], in: [pizza]).isEmpty)
    }
}
