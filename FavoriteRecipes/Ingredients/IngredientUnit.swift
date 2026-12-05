import Foundation

/// A measuring unit the app can convert between.
enum IngredientUnit: String, Codable, CaseIterable {
    case gram, kilogram, milliliter, liter, deciliter, centiliter
    case ounce, pound, fluidOunce, cup, tablespoon, teaspoon

    /// What the unit measures. Only units of the same kind can be added up or converted.
    enum Kind: String, Codable {
        case mass, volume
    }

    var kind: Kind {
        switch self {
        case .gram, .kilogram, .ounce, .pound: .mass
        default: .volume
        }
    }

    /// The size in grams (mass) or millilitres (volume). A cup is the US cup of 240 ml.
    var baseAmount: Double {
        switch self {
        case .gram:       1
        case .kilogram:   1_000
        case .ounce:      28.349_5
        case .pound:      453.592
        case .milliliter: 1
        case .liter:      1_000
        case .deciliter:  100
        case .centiliter: 10
        case .fluidOunce: 29.573_5
        case .cup:        240
        case .tablespoon: 15
        case .teaspoon:   5
        }
    }

    /// Units from the metric system. The tablespoon and teaspoon belong to both systems.
    var isMetric: Bool {
        switch self {
        case .gram, .kilogram, .milliliter, .liter, .deciliter, .centiliter: true
        default: false
        }
    }

    var isImperial: Bool {
        switch self {
        case .ounce, .pound, .fluidOunce, .cup: true
        default: false
        }
    }

    /// Short written form used when a unit is shown after a conversion.
    var symbol: String {
        switch self {
        case .gram:       "g"
        case .kilogram:   "kg"
        case .milliliter: "ml"
        case .liter:      "l"
        case .deciliter:  "dl"
        case .centiliter: "cl"
        case .ounce:      "oz"
        case .pound:      "lb"
        case .fluidOunce: "fl oz"
        case .cup:        "cup"
        case .tablespoon: "tbsp"
        case .teaspoon:   "tsp"
        }
    }

    /// Recognizes written units in English, German, Spanish, Italian and French,
    /// e.g. "g", "Gramm", "EL", "tablespoons", "cucharadas", "cucchiai", "c.à.s.".
    /// French spoons written as several words ("c. à s.") are read by `IngredientParser`.
    init?(word: String) {
        let key = word.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ". "))
        guard let unit = Self.unitsByWord[key] else { return nil }
        self = unit
    }

    /// Every written form of each unit, looked up by `init(word:)`.
    private static let unitsByWord: [String: IngredientUnit] = {
        let words: [IngredientUnit: [String]] = [
            .gram:       ["g", "gr", "gram", "grams", "gramm", "gramo", "gramos", "grammo", "grammi",
                          "gramme", "grammes"],
            .kilogram:   ["kg", "kilo", "kilos", "kilogram", "kilogramm", "kilogramo", "kilogramos",
                          "chilogrammo", "chilogrammi", "kilogramme", "kilogrammes"],
            .milliliter: ["ml", "milliliter", "millilitre", "milliliters", "mililitro", "mililitros",
                          "millilitro", "millilitri", "millilitres"],
            .liter:      ["l", "liter", "litre", "liters", "litres", "litro", "litros", "litri"],
            .deciliter:  ["dl", "deziliter", "deciliter", "decilitro", "decilitros", "decilitri",
                          "décilitre", "décilitres"],
            .centiliter: ["cl", "zentiliter", "centiliter", "centilitro", "centilitros", "centilitri",
                          "centilitre", "centilitres"],
            .ounce:      ["oz", "ounce", "ounces"],
            .pound:      ["lb", "lbs", "pound", "pounds"],
            .fluidOunce: ["floz", "fl-oz"],
            .cup:        ["cup", "cups", "tasse", "tassen", "taza", "tazas", "tazza", "tazze", "tasses"],
            .tablespoon: ["tbsp", "tbs", "tablespoon", "tablespoons", "el", "esslöffel", "essloeffel",
                          "cda", "cdas", "cucharada", "cucharadas", "cucchiaio", "cucchiai", "c.à.s", "càs"],
            .teaspoon:   ["tsp", "teaspoon", "teaspoons", "tl", "teelöffel", "teeloeffel",
                          "cdta", "cdtas", "cdita", "cditas", "cucharadita", "cucharaditas",
                          "cucchiaino", "cucchiaini", "c.à.c", "càc"]
        ]
        var result: [String: IngredientUnit] = [:]
        for (unit, forms) in words {
            for form in forms { result[form] = unit }
        }
        return result
    }()

    /// "cloves" and "clove" (or "Zehen" and "Zehe", "spicchi" and "spicchio") are the same counting word.
    static func canonicalCountingWord(_ word: String) -> String {
        let lowered = word.lowercased()
        if let singular = italianSingulars[lowered] { return singular }
        // Dropping a letter would turn "spicchio" into the plural "spicchi".
        if italianSingulars.values.contains(lowered) { return lowered }
        // The shortest form that is a known counting word: "cloves" -> "clove", "Zehen" -> "zehe".
        let shorter = [String(lowered.dropLast(2)), String(lowered.dropLast(1))]
        return shorter.first { countingWords.contains($0) } ?? lowered
    }

    /// Words for things counted rather than measured; they are kept as written.
    static let countingWords: Set<String> = [
        "clove", "cloves", "zehe", "zehen", "pinch", "pinches", "prise", "prisen",
        "can", "cans", "tin", "tins", "dose", "dosen", "bunch", "bunches", "bund",
        "slice", "slices", "scheibe", "scheiben", "piece", "pieces", "stück", "stk",
        "sprig", "sprigs", "zweig", "zweige", "packet", "packets", "pack", "package", "packages",
        "päckchen", "pkg", "head", "heads", "kopf", "stalk", "stalks", "stange", "stangen",
        "handful", "handvoll", "dash", "dashes", "spritzer", "knob", "bottle", "flasche",
        // Spanish
        "diente", "dientes", "pizca", "pizcas", "lata", "latas", "manojo", "manojos", "loncha", "lonchas",
        "rodaja", "rodajas", "rebanada", "rebanadas", "ramita", "ramitas", "paquete", "paquetes",
        "puñado", "puñados", "trozo", "trozos", "botella", "botellas", "cabeza", "cabezas",
        // Italian
        "spicchio", "spicchi", "pizzico", "pizzichi", "fetta", "fette", "scatola", "scatole",
        "lattina", "lattine", "mazzo", "mazzi", "mazzetto", "mazzetti", "rametto", "rametti",
        "bustina", "bustine", "confezione", "confezioni", "manciata", "manciate", "pezzo", "pezzi",
        "bottiglia", "bottiglie", "cespo", "cespi",
        // French
        "gousse", "gousses", "pincée", "pincées", "boîte", "boîtes", "botte", "bottes", "tranche", "tranches",
        "brin", "brins", "sachet", "sachets", "paquet", "paquets", "poignée", "poignées",
        "morceau", "morceaux", "bouteille", "bouteilles", "tête", "têtes"
    ]

    /// Italian plurals change the last letter ("spicchio" → "spicchi"), so dropping letters does not find the singular.
    private static let italianSingulars: [String: String] = [
        "spicchi": "spicchio", "pizzichi": "pizzico", "fette": "fetta", "scatole": "scatola",
        "lattine": "lattina", "mazzi": "mazzo", "mazzetti": "mazzetto", "rametti": "rametto",
        "bustine": "bustina", "confezioni": "confezione", "manciate": "manciata", "pezzi": "pezzo",
        "bottiglie": "bottiglia", "cespi": "cespo"
    ]
}
