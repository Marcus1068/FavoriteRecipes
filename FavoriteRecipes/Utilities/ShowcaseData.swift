import Foundation
import SwiftData
import UIKit

// The recipe texts below read best on one line each.
// swiftlint:disable line_length

/// Recipes with photos, ratings and full texts for App Store screenshots.
///
/// Loaded only together with `-ui-testing` and the launch argument `-ui-showcase`,
/// so it never touches a real library. The texts are German when the app runs in
/// German and English otherwise.
enum ShowcaseData {
    static var isActive: Bool { CommandLine.arguments.contains("-ui-showcase") }

    /// A screen to open right after launch, for platforms where UI tests cannot tap
    /// through the app (Mac): `-ui-showcase-screen reading|cooking|shopping`.
    enum Screen: String {
        case reading, cooking, shopping
    }

    static var screen: Screen? {
        guard isActive, let index = CommandLine.arguments.firstIndex(of: "-ui-showcase-screen"),
              CommandLine.arguments.indices.contains(index + 1)
        else { return nil }
        return Screen(rawValue: CommandLine.arguments[index + 1])
    }

    /// Whether the recipes screen should open the featured recipe on launch.
    static var opensRecipe: Bool { screen == .reading || screen == .cooking }

    /// Fills the shopping list with the first two recipes, starts a timer for the cooking
    /// screen and picks the tab to show.
    static func prepare(container: ModelContainer, shopping: ShoppingStore, timers: TimerCenter, navigation: AppNavigation) {
        let newestFirst = FetchDescriptor<Recipe>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        let recipes = ((try? container.mainContext.fetch(newestFirst)) ?? []).filter { !$0.isFavorite }
        for recipe in recipes.prefix(2) {
            shopping.add(recipe.shoppingRecipe)
        }
        switch screen {
        case .shopping:
            navigation.selectedTab = .shopping
        case .cooking:
            if let featured = recipes.first {
                let length = Duration.seconds(600)
                    .formatted(.units(allowed: [.hours, .minutes, .seconds], width: .abbreviated))
                _ = timers.start(seconds: 600, title: "\(featured.displayName) · \(length)")
            }
        default:
            break
        }
    }

    private struct Entry {
        let image: String
        let name: (en: String, de: String)
        let category: RecipeCategory
        let rating: Int
        var isFavorite = false
        var servings: Int?
        var prep: Int?
        var cook: Int?
        var tags: (en: [String], de: [String]) = ([], [])
        var ingredients: (en: String, de: String) = ("", "")
        var steps: (en: String, de: String) = ("", "")
        var notes: (en: String, de: String)?
        var cooked: [(daysAgo: Int, note: (en: String, de: String)?)] = []
    }

    // Listed from newest to oldest. The asset names are historical; each entry is named
    // after what its photo shows. The first non-favorite is the card in front.
    private static let entries: [Entry] = [
        Entry(
            image: "sample_sea_bass",
            name: ("Pizza with Burrata", "Pizza mit Burrata"),
            category: .vegetarian, rating: 5,
            servings: 2, prep: 20, cook: 8,
            tags: (["pizza", "weekend"], ["pizza", "wochenende"]),
            ingredients: (
                "500 g flour\n325 ml water\n7 g yeast\n10 g salt\n200 g cherry tomatoes\n2 burrata\n2 tbsp olive oil\nFresh basil",
                "500 g Mehl\n325 ml Wasser\n7 g Hefe\n10 g Salz\n200 g Kirschtomaten\n2 Burrata\n2 EL Olivenöl\nFrisches Basilikum"
            ),
            steps: (
                """
                1. Knead flour, water, yeast and salt into a smooth dough for 10 minutes.
                2. Cover the dough and let it rise for 60 minutes.
                3. Shape two pizzas and top them with halved cherry tomatoes and olive oil.
                4. Bake at 250 °C for 8 minutes, then tear the burrata over the top and add basil.
                """,
                """
                1. Mehl, Wasser, Hefe und Salz 10 Minuten zu einem glatten Teig kneten.
                2. Teig abdecken und 60 Minuten gehen lassen.
                3. Zwei Pizzen formen und mit halbierten Kirschtomaten und Olivenöl belegen.
                4. Bei 250 °C 8 Minuten backen, dann die Burrata darüberzupfen und Basilikum dazugeben.
                """
            ),
            notes: ("Add the burrata only after baking so it stays creamy.", "Burrata erst nach dem Backen dazugeben, dann bleibt sie cremig."),
            cooked: [(24, nil), (9, (en: "Dough rested overnight – even better", de: "Teig über Nacht gehen lassen – noch besser"))]
        ),
        Entry(
            image: "sample_salmon",
            name: ("Pizza Margherita", "Pizza Margherita"),
            category: .vegetarian, rating: 5, isFavorite: true, servings: 2, prep: 90, cook: 10,
            tags: (["pizza"], ["pizza"]),
            ingredients: ("500 g flour\n7 g yeast\n400 g tomatoes\n250 g mozzarella", "500 g Mehl\n7 g Hefe\n400 g Tomaten\n250 g Mozzarella"),
            steps: ("1. Let the dough rise for 60 minutes.\n2. Bake at 250 °C for 10 minutes.", "1. Teig 60 Minuten gehen lassen.\n2. Bei 250 °C 10 Minuten backen.")
        ),
        Entry(
            image: "sample_carbonara",
            name: ("Roast Chicken Legs", "Ofen-Hähnchenschenkel"),
            category: .meat, rating: 5, isFavorite: true, servings: 4, prep: 10, cook: 45,
            ingredients: ("4 chicken legs\n2 tbsp paprika\n3 tbsp olive oil\n2 cloves garlic", "4 Hähnchenschenkel\n2 EL Paprikapulver\n3 EL Olivenöl\n2 Knoblauchzehen"),
            steps: ("1. Rub the chicken with oil and spices.\n2. Roast at 200 °C for 45 minutes.", "1. Hähnchen mit Öl und Gewürzen einreiben.\n2. Bei 200 °C 45 Minuten im Ofen garen.")
        ),
        Entry(
            image: "sample_margherita",
            name: ("Chicken Caesar Salad", "Caesar Salad mit Hähnchen"),
            category: .meat, rating: 4, isFavorite: true, servings: 2, prep: 15, cook: 10,
            ingredients: ("1 romaine lettuce\n2 chicken breasts\n50 g Parmesan\nCroutons", "1 Römersalat\n2 Hähnchenbrüste\n50 g Parmesan\nCroutons")
        ),
        Entry(
            image: "sample_beef_ramen",
            name: ("Schnitzel with Curly Fries", "Schnitzel mit Curly Fries"),
            category: .meat, rating: 4, servings: 2, prep: 15, cook: 20,
            tags: (["classic"], ["klassiker"]),
            ingredients: ("2 pork cutlets\n2 eggs\n100 g breadcrumbs\n400 g curly fries", "2 Schweineschnitzel\n2 Eier\n100 g Semmelbrösel\n400 g Curly Fries"),
            steps: ("1. Bread the cutlets.\n2. Fry for 3 minutes on each side.", "1. Schnitzel panieren.\n2. Pro Seite 3 Minuten braten.")
        ),
        Entry(
            image: "sample_pad_thai",
            name: ("Sweet and Sour Chicken", "Süß-saures Hähnchen"),
            category: .meat, rating: 4, servings: 4, prep: 20, cook: 15,
            ingredients: ("600 g chicken\n2 peppers\n1 pineapple\n4 tbsp ketchup\n3 tbsp vinegar", "600 g Hähnchen\n2 Paprika\n1 Ananas\n4 EL Ketchup\n3 EL Essig")
        ),
        Entry(
            image: "sample_mushroom_risotto",
            name: ("Eggs Benedict", "Eggs Benedict"),
            category: .meat, rating: 4, servings: 2, prep: 10, cook: 15,
            tags: (["brunch"], ["brunch"]),
            ingredients: ("4 eggs\n2 English muffins\n4 slices ham\n100 g butter", "4 Eier\n2 English Muffins\n4 Scheiben Schinken\n100 g Butter")
        ),
        Entry(
            image: "sample_caesar_salad",
            name: ("Currywurst with Fries", "Currywurst mit Pommes"),
            category: .meat, rating: 4, servings: 2, prep: 5, cook: 20,
            tags: (["classic"], ["klassiker"]),
            ingredients: ("4 sausages\n400 g fries\n200 ml curry ketchup", "4 Bratwürste\n400 g Pommes\n200 ml Curry-Ketchup")
        ),
        Entry(
            image: "sample_buddha_bowl",
            name: ("Crispy Chicken Cutlets", "Knusprige Hähnchenschnitzel"),
            category: .meat, rating: 4, servings: 4, prep: 15, cook: 10,
            ingredients: ("600 g chicken breast\n2 eggs\n100 g panko", "600 g Hähnchenbrust\n2 Eier\n100 g Panko")
        ),
        Entry(
            image: "sample_tikka_masala",
            name: ("Breakfast Sandwich", "Frühstücks-Sandwich"),
            category: .meat, rating: 3, servings: 1, prep: 10,
            tags: (["brunch"], ["brunch"]),
            ingredients: ("1 baguette\n2 eggs\n2 slices ham\nLettuce", "1 Baguette\n2 Eier\n2 Scheiben Schinken\nSalat")
        )
    ]

    static func seed(_ context: ModelContext) {
        let german = Locale.preferredLanguages.first?.hasPrefix("de") == true
        let now = Date.now

        for (index, entry) in entries.enumerated() {
            let recipe = Recipe(name: german ? entry.name.de : entry.name.en, category: entry.category, isFavorite: entry.isFavorite)
            recipe.createdAt = now.addingTimeInterval(Double(-index) * 86_400)
            recipe.rating = entry.rating
            recipe.servings = entry.servings
            recipe.prepMinutes = entry.prep
            recipe.cookMinutes = entry.cook
            recipe.tags = german ? entry.tags.de : entry.tags.en
            recipe.ingredientsText = german ? entry.ingredients.de : entry.ingredients.en
            let steps = german ? entry.steps.de : entry.steps.en
            recipe.instructions = steps.isEmpty ? nil : steps
            recipe.notes = entry.notes.map { german ? $0.de : $0.en }
            recipe.recipeImageData = UIImage(named: entry.image)?.jpegDataFitting()
            for cooked in entry.cooked {
                let note = cooked.note.map { german ? $0.de : $0.en }
                recipe.markCooked(on: now.addingTimeInterval(Double(-cooked.daysAgo) * 86_400), note: note)
            }
            context.insert(recipe)
        }
        try? context.save()
    }
}
// swiftlint:enable line_length
