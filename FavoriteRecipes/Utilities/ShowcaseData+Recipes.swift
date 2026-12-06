import Foundation
import SwiftData
import UIKit

// The recipe texts below read best on one line each.
// swiftlint:disable line_length

extension ShowcaseData {
    private struct Entry {
        let image: String
        let name: ShowcaseLocalized<String>
        let category: RecipeCategory
        let rating: Int
        var isFavorite = false
        var servings: Int?
        var prep: Int?
        var cook: Int?
        var tags: ShowcaseLocalized<[String]> = ShowcaseLocalized([])
        var ingredients: ShowcaseLocalized<String> = ShowcaseLocalized("")
        var steps: ShowcaseLocalized<String> = ShowcaseLocalized("")
        var notes: ShowcaseLocalized<String>?
        var cooked: [(daysAgo: Int, note: ShowcaseLocalized<String>?)] = []
    }

    // Listed from newest to oldest. The asset names are historical; each entry is named
    // after what its photo shows. The first non-favorite is the card in front.
    // Spanish, Italian and French write oil in ml, because the ingredient parser only knows
    // English and German spoon units and the shopping list would otherwise show "2 cucharadas".
    private static let entries: [Entry] = [
        Entry(
            image: "sample_sea_bass",
            name: ShowcaseLocalized(en: "Pizza with Burrata", de: "Pizza mit Burrata", es: "Pizza con burrata", it: "Pizza con burrata", fr: "Pizza à la burrata"),
            category: .vegetarian, rating: 5,
            servings: 2, prep: 20, cook: 8,
            tags: ShowcaseLocalized(en: ["pizza", "weekend"], de: ["pizza", "wochenende"], es: ["pizza", "fin de semana"], it: ["pizza", "weekend"], fr: ["pizza", "week-end"]),
            ingredients: ShowcaseLocalized(
                en: "500 g flour\n325 ml water\n7 g yeast\n10 g salt\n200 g cherry tomatoes\n2 burrata\n2 tbsp olive oil\nFresh basil",
                de: "500 g Mehl\n325 ml Wasser\n7 g Hefe\n10 g Salz\n200 g Kirschtomaten\n2 Burrata\n2 EL Olivenöl\nFrisches Basilikum",
                es: "500 g de harina\n325 ml de agua\n7 g de levadura\n10 g de sal\n200 g de tomates cherry\n2 burratas\n30 ml de aceite de oliva\nAlbahaca fresca",
                it: "500 g di farina\n325 ml di acqua\n7 g di lievito\n10 g di sale\n200 g di pomodorini\n2 burrate\n30 ml di olio d'oliva\nBasilico fresco",
                fr: "500 g de farine\n325 ml d'eau\n7 g de levure\n10 g de sel\n200 g de tomates cerises\n2 burratas\n30 ml d'huile d'olive\nBasilic frais"
            ),
            steps: ShowcaseLocalized(
                en: """
                1. Knead flour, water, yeast and salt into a smooth dough for 10 minutes.
                2. Cover the dough and let it rise for 60 minutes.
                3. Shape two pizzas and top them with halved cherry tomatoes and olive oil.
                4. Bake at 250 °C for 8 minutes, then tear the burrata over the top and add basil.
                """,
                de: """
                1. Mehl, Wasser, Hefe und Salz 10 Minuten zu einem glatten Teig kneten.
                2. Teig abdecken und 60 Minuten gehen lassen.
                3. Zwei Pizzen formen und mit halbierten Kirschtomaten und Olivenöl belegen.
                4. Bei 250 °C 8 Minuten backen, dann die Burrata darüberzupfen und Basilikum dazugeben.
                """,
                es: """
                1. Amasa la harina, el agua, la levadura y la sal durante 10 minutos hasta obtener una masa lisa.
                2. Tapa la masa y déjala reposar 60 minutos.
                3. Forma dos pizzas y cúbrelas con los tomates cherry partidos por la mitad y el aceite de oliva.
                4. Hornea a 250 °C durante 8 minutos, luego reparte la burrata en trozos por encima y añade la albahaca.
                """,
                it: """
                1. Impasta farina, acqua, lievito e sale per 10 minuti fino a ottenere un impasto liscio.
                2. Copri l'impasto e lascialo lievitare per 60 minuti.
                3. Stendi due pizze e condiscile con i pomodorini tagliati a metà e l'olio d'oliva.
                4. Cuoci a 250 °C per 8 minuti, poi spezzetta la burrata sopra e aggiungi il basilico.
                """,
                fr: """
                1. Pétrissez la farine, l'eau, la levure et le sel pendant 10 minutes pour obtenir une pâte lisse.
                2. Couvrez la pâte et laissez-la lever 60 minutes.
                3. Façonnez deux pizzas et garnissez-les de tomates cerises coupées en deux et d'huile d'olive.
                4. Faites cuire à 250 °C pendant 8 minutes, puis déchirez la burrata par-dessus et ajoutez le basilic.
                """
            ),
            notes: ShowcaseLocalized(
                en: "Add the burrata only after baking so it stays creamy.",
                de: "Burrata erst nach dem Backen dazugeben, dann bleibt sie cremig.",
                es: "Añade la burrata solo después de hornear para que quede cremosa.",
                it: "Aggiungi la burrata solo dopo la cottura, così resta cremosa.",
                fr: "Ajoutez la burrata seulement après la cuisson pour qu'elle reste crémeuse."
            ),
            cooked: [(24, nil), (9, ShowcaseLocalized(
                en: "Dough rested overnight – even better",
                de: "Teig über Nacht gehen lassen – noch besser",
                es: "Masa reposada toda la noche: aún mejor",
                it: "Impasto lievitato tutta la notte: ancora meglio",
                fr: "Pâte levée toute la nuit : encore meilleure"
            ))]
        ),
        Entry(
            image: "sample_salmon",
            name: ShowcaseLocalized("Pizza Margherita"),
            category: .vegetarian, rating: 5, isFavorite: true, servings: 2, prep: 90, cook: 10,
            tags: ShowcaseLocalized(["pizza"]),
            ingredients: ShowcaseLocalized(
                en: "500 g flour\n7 g yeast\n400 g tomatoes\n250 g mozzarella",
                de: "500 g Mehl\n7 g Hefe\n400 g Tomaten\n250 g Mozzarella",
                es: "500 g de harina\n7 g de levadura\n400 g de tomates\n250 g de mozzarella",
                it: "500 g di farina\n7 g di lievito\n400 g di pomodori\n250 g di mozzarella",
                fr: "500 g de farine\n7 g de levure\n400 g de tomates\n250 g de mozzarella"
            ),
            steps: ShowcaseLocalized(
                en: "1. Let the dough rise for 60 minutes.\n2. Bake at 250 °C for 10 minutes.",
                de: "1. Teig 60 Minuten gehen lassen.\n2. Bei 250 °C 10 Minuten backen.",
                es: "1. Deja reposar la masa 60 minutos.\n2. Hornea a 250 °C durante 10 minutos.",
                it: "1. Lascia lievitare l'impasto per 60 minuti.\n2. Cuoci a 250 °C per 10 minuti.",
                fr: "1. Laissez lever la pâte 60 minutes.\n2. Faites cuire à 250 °C pendant 10 minutes."
            )
        ),
        Entry(
            image: "sample_carbonara",
            name: ShowcaseLocalized(en: "Roast Chicken Legs", de: "Ofen-Hähnchenschenkel", es: "Muslos de pollo al horno", it: "Cosce di pollo al forno", fr: "Cuisses de poulet rôties"),
            category: .meat, rating: 5, isFavorite: true, servings: 4, prep: 10, cook: 45,
            ingredients: ShowcaseLocalized(
                en: "4 chicken legs\n2 tbsp paprika\n3 tbsp olive oil\n2 cloves garlic",
                de: "4 Hähnchenschenkel\n2 EL Paprikapulver\n3 EL Olivenöl\n2 Knoblauchzehen",
                es: "4 muslos de pollo\n2 cucharadas de pimentón\n3 cucharadas de aceite de oliva\n2 dientes de ajo",
                it: "4 cosce di pollo\n2 cucchiai di paprika\n3 cucchiai di olio d'oliva\n2 spicchi d'aglio",
                fr: "4 cuisses de poulet\n2 c. à s. de paprika\n3 c. à s. d'huile d'olive\n2 gousses d'ail"
            ),
            steps: ShowcaseLocalized(
                en: "1. Rub the chicken with oil and spices.\n2. Roast at 200 °C for 45 minutes.",
                de: "1. Hähnchen mit Öl und Gewürzen einreiben.\n2. Bei 200 °C 45 Minuten im Ofen garen.",
                es: "1. Unta el pollo con el aceite y las especias.\n2. Ásalo a 200 °C durante 45 minutos.",
                it: "1. Strofina il pollo con olio e spezie.\n2. Cuoci in forno a 200 °C per 45 minuti.",
                fr: "1. Frottez le poulet avec l'huile et les épices.\n2. Faites rôtir à 200 °C pendant 45 minutes."
            )
        ),
        Entry(
            image: "sample_margherita",
            name: ShowcaseLocalized(en: "Chicken Caesar Salad", de: "Caesar Salad mit Hähnchen", es: "Ensalada César con pollo", it: "Insalata Caesar con pollo", fr: "Salade César au poulet"),
            category: .salad, rating: 4, isFavorite: true, servings: 2, prep: 15, cook: 10,
            ingredients: ShowcaseLocalized(
                en: "1 romaine lettuce\n2 chicken breasts\n50 g Parmesan\nCroutons",
                de: "1 Römersalat\n2 Hähnchenbrüste\n50 g Parmesan\nCroutons",
                es: "1 lechuga romana\n2 pechugas de pollo\n50 g de parmesano\nPicatostes",
                it: "1 lattuga romana\n2 petti di pollo\n50 g di parmigiano\nCrostini",
                fr: "1 laitue romaine\n2 blancs de poulet\n50 g de parmesan\nCroûtons"
            )
        ),
        Entry(
            image: "sample_beef_ramen",
            name: ShowcaseLocalized(en: "Schnitzel with Curly Fries", de: "Schnitzel mit Curly Fries", es: "Escalope con patatas rizadas", it: "Cotoletta con patatine a spirale", fr: "Escalope panée et frites bouclées"),
            category: .meat, rating: 4, servings: 2, prep: 15, cook: 20,
            tags: ShowcaseLocalized(en: ["classic"], de: ["klassiker"], es: ["clásico"], it: ["classico"], fr: ["classique"]),
            ingredients: ShowcaseLocalized(
                en: "2 pork cutlets\n2 eggs\n100 g breadcrumbs\n400 g curly fries",
                de: "2 Schweineschnitzel\n2 Eier\n100 g Semmelbrösel\n400 g Curly Fries",
                es: "2 filetes de cerdo\n2 huevos\n100 g de pan rallado\n400 g de patatas rizadas",
                it: "2 fettine di maiale\n2 uova\n100 g di pangrattato\n400 g di patatine a spirale",
                fr: "2 escalopes de porc\n2 œufs\n100 g de chapelure\n400 g de frites bouclées"
            ),
            steps: ShowcaseLocalized(
                en: "1. Bread the cutlets.\n2. Fry for 3 minutes on each side.",
                de: "1. Schnitzel panieren.\n2. Pro Seite 3 Minuten braten.",
                es: "1. Empana los filetes.\n2. Fríelos 3 minutos por cada lado.",
                it: "1. Impana le fettine.\n2. Friggile per 3 minuti per lato.",
                fr: "1. Panez les escalopes.\n2. Faites-les frire 3 minutes de chaque côté."
            )
        ),
        Entry(
            image: "sample_pad_thai",
            name: ShowcaseLocalized(en: "Sweet and Sour Chicken", de: "Süß-saures Hähnchen", es: "Pollo agridulce", it: "Pollo in agrodolce", fr: "Poulet aigre-doux"),
            category: .meat, rating: 4, servings: 4, prep: 20, cook: 15,
            ingredients: ShowcaseLocalized(
                en: "600 g chicken\n2 peppers\n1 pineapple\n4 tbsp ketchup\n3 tbsp vinegar",
                de: "600 g Hähnchen\n2 Paprika\n1 Ananas\n4 EL Ketchup\n3 EL Essig",
                es: "600 g de pollo\n2 pimientos\n1 piña\n4 cucharadas de kétchup\n3 cucharadas de vinagre",
                it: "600 g di pollo\n2 peperoni\n1 ananas\n4 cucchiai di ketchup\n3 cucchiai di aceto",
                fr: "600 g de poulet\n2 poivrons\n1 ananas\n4 c. à s. de ketchup\n3 c. à s. de vinaigre"
            )
        ),
        Entry(
            image: "sample_mushroom_risotto",
            name: ShowcaseLocalized(en: "Eggs Benedict", de: "Eggs Benedict", es: "Huevos Benedict", it: "Uova alla Benedict", fr: "Œufs Bénédicte"),
            category: .breakfast, rating: 4, servings: 2, prep: 10, cook: 15,
            tags: ShowcaseLocalized(["brunch"]),
            ingredients: ShowcaseLocalized(
                en: "4 eggs\n2 English muffins\n4 slices ham\n100 g butter",
                de: "4 Eier\n2 English Muffins\n4 Scheiben Schinken\n100 g Butter",
                es: "4 huevos\n2 muffins ingleses\n4 lonchas de jamón\n100 g de mantequilla",
                it: "4 uova\n2 muffin inglesi\n4 fette di prosciutto cotto\n100 g di burro",
                fr: "4 œufs\n2 muffins anglais\n4 tranches de jambon\n100 g de beurre"
            )
        ),
        Entry(
            image: "sample_caesar_salad",
            name: ShowcaseLocalized(en: "Currywurst with Fries", de: "Currywurst mit Pommes", es: "Currywurst con patatas fritas", it: "Currywurst con patatine", fr: "Currywurst et frites"),
            category: .meat, rating: 4, servings: 2, prep: 5, cook: 20,
            tags: ShowcaseLocalized(en: ["classic"], de: ["klassiker"], es: ["clásico"], it: ["classico"], fr: ["classique"]),
            ingredients: ShowcaseLocalized(
                en: "4 sausages\n400 g fries\n200 ml curry ketchup",
                de: "4 Bratwürste\n400 g Pommes\n200 ml Curry-Ketchup",
                es: "4 salchichas\n400 g de patatas fritas\n200 ml de kétchup al curry",
                it: "4 salsicce\n400 g di patatine fritte\n200 ml di ketchup al curry",
                fr: "4 saucisses\n400 g de frites\n200 ml de ketchup au curry"
            )
        ),
        Entry(
            image: "sample_buddha_bowl",
            name: ShowcaseLocalized(en: "Crispy Chicken Cutlets", de: "Knusprige Hähnchenschnitzel", es: "Filetes de pollo crujientes", it: "Cotolette di pollo croccanti", fr: "Escalopes de poulet croustillantes"),
            category: .meat, rating: 4, servings: 4, prep: 15, cook: 10,
            ingredients: ShowcaseLocalized(
                en: "600 g chicken breast\n2 eggs\n100 g panko",
                de: "600 g Hähnchenbrust\n2 Eier\n100 g Panko",
                es: "600 g de pechuga de pollo\n2 huevos\n100 g de panko",
                it: "600 g di petto di pollo\n2 uova\n100 g di panko",
                fr: "600 g de blanc de poulet\n2 œufs\n100 g de panko"
            )
        ),
        Entry(
            image: "sample_tikka_masala",
            name: ShowcaseLocalized(en: "Breakfast Sandwich", de: "Frühstücks-Sandwich", es: "Sándwich de desayuno", it: "Panino per la colazione", fr: "Sandwich du petit-déjeuner"),
            category: .breakfast, rating: 3, servings: 1, prep: 10,
            tags: ShowcaseLocalized(["brunch"]),
            ingredients: ShowcaseLocalized(
                en: "1 baguette\n2 eggs\n2 slices ham\nLettuce",
                de: "1 Baguette\n2 Eier\n2 Scheiben Schinken\nSalat",
                es: "1 baguette\n2 huevos\n2 lonchas de jamón\nLechuga",
                it: "1 baguette\n2 uova\n2 fette di prosciutto cotto\nInsalata",
                fr: "1 baguette\n2 œufs\n2 tranches de jambon\nSalade"
            )
        )
    ]

    /// The language the app runs in, as a two-letter code; English unless it is translated.
    private static var language: String {
        let code = String((Locale.preferredLanguages.first ?? "en").prefix(2))
        return ["de", "es", "it", "fr"].contains(code) ? code : "en"
    }

    static func seed(_ context: ModelContext) {
        let language = language
        let now = Date.now

        for (index, entry) in entries.enumerated() {
            let recipe = Recipe(name: entry.name(language), category: entry.category, isFavorite: entry.isFavorite)
            recipe.createdAt = now.addingTimeInterval(Double(-index) * 86_400)
            recipe.rating = entry.rating
            recipe.servings = entry.servings
            recipe.prepMinutes = entry.prep
            recipe.cookMinutes = entry.cook
            recipe.tags = entry.tags(language)
            recipe.ingredientsText = entry.ingredients(language)
            let steps = entry.steps(language)
            recipe.instructions = steps.isEmpty ? nil : steps
            recipe.notes = entry.notes.map { $0(language) }
            recipe.recipeImageData = UIImage(named: entry.image)?.jpegDataFitting()
            for cooked in entry.cooked {
                let note = cooked.note.map { $0(language) }
                recipe.markCooked(on: now.addingTimeInterval(Double(-cooked.daysAgo) * 86_400), note: note)
            }
            context.insert(recipe)
        }
        try? context.save()
    }
}
// swiftlint:enable line_length
