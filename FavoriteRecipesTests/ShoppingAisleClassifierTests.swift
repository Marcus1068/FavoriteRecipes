import Testing
@testable import FavoriteRecipes

struct ShoppingAisleClassifierTests {

    @Test(arguments: [
        ("Kirschtomaten", ShoppingAisle.produce),
        ("Zwiebeln", .produce),
        ("Frisches Basilikum", .produce),
        ("Mehl", .baking),
        ("Hefe", .baking),
        ("Salz", .spices),
        ("Burrata", .dairy),
        ("Eier", .dairy),
        ("Olivenöl", .pantry),
        ("Semmelbrösel", .pantry),
        ("Schweineschnitzel", .meatAndFish),
        ("Hähnchenbrustfilet", .meatAndFish),
        ("Curly Fries", .frozen),
        ("Weißwein", .drinks),
        ("Brötchen", .bakery)
    ])
    func germanNames(name: String, aisle: ShoppingAisle) {
        #expect(ShoppingAisleClassifier.aisle(for: name) == aisle)
    }

    @Test(arguments: [
        ("cherry tomatoes", ShoppingAisle.produce),
        ("onions", .produce),
        ("eggs", .dairy),
        ("olive oil", .pantry),
        ("chicken breast", .meatAndFish),
        ("pomodorini", .produce),
        ("guanciale", .meatAndFish),
        ("pecorino", .dairy),
        ("cebolla", .produce),
        ("harina", .baking),
        ("beurre", .dairy),
        ("huile d'olive", .pantry)
    ])
    func otherLanguages(name: String, aisle: ShoppingAisle) {
        #expect(ShoppingAisleClassifier.aisle(for: name) == aisle)
    }

    @Test func theLongestKeywordWins() {
        #expect(ShoppingAisleClassifier.aisle(for: "Tomatenmark") == .pantry)
        #expect(ShoppingAisleClassifier.aisle(for: "Kokosmilch") == .pantry)
        #expect(ShoppingAisleClassifier.aisle(for: "Erdnussbutter") == .pantry)
        #expect(ShoppingAisleClassifier.aisle(for: "Zuckerschoten") == .produce)
        #expect(ShoppingAisleClassifier.aisle(for: "Paprikapulver") == .spices)
    }

    @Test func shortKeywordsOnlyMatchWholeWords() {
        // "Reis" holds "eis" and "Brei" holds "ei", but neither is ice cream or an egg.
        #expect(ShoppingAisleClassifier.aisle(for: "Reis") == .pantry)
        #expect(ShoppingAisleClassifier.aisle(for: "Eisbergsalat") == .produce)
        #expect(ShoppingAisleClassifier.aisle(for: "Eis") == .frozen)
    }

    @Test func frozenMarkersWin() {
        #expect(ShoppingAisleClassifier.aisle(for: "TK-Erbsen") == .frozen)
        #expect(ShoppingAisleClassifier.aisle(for: "Tiefkühlspinat") == .frozen)
        #expect(ShoppingAisleClassifier.aisle(for: "frozen spinach") == .frozen)
    }

    @Test func unknownThingsGoToOther() {
        #expect(ShoppingAisleClassifier.aisle(for: "Küchenrolle") == .other)
        #expect(ShoppingAisleClassifier.aisle(for: "") == .other)
    }
}
