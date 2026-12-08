import Foundation
import NaturalLanguage

/// Prepares a cooking step for the voice: finds the recipe's language and writes out
/// abbreviations that a voice would otherwise spell letter by letter, such as "EL".
nonisolated enum SpeechText {
    /// The language the steps are written in, such as "de", or `nil` when it cannot be told.
    static func language(of steps: [String]) -> String? {
        let recognizer = NLLanguageRecognizer()
        recognizer.processString(steps.joined(separator: "\n"))
        guard let language = recognizer.dominantLanguage, language != .undetermined else { return nil }
        return language.rawValue
    }

    /// The step as it should be spoken, with the abbreviations of its language written out.
    static func spoken(_ step: String, language: String?) -> String {
        let code = language?.split(separator: "-").first.map(String.init) ?? ""
        var text = step
        for (abbreviation, word) in abbreviations[code] ?? [] {
            text = text.replacing(pattern(for: abbreviation), with: word)
        }
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Matches the abbreviation as a word of its own, so "ca." does not match the end of "Paprika.".
    private static func pattern(for abbreviation: String) -> Regex<Substring> {
        let endsInLetter = abbreviation.last?.isLetter ?? false
        let escaped = NSRegularExpression.escapedPattern(for: abbreviation)
        let source = "\\b" + escaped + (endsInLetter ? "\\b" : "")
        // The pattern is built from fixed, escaped text, so it always compiles.
        return (try? Regex<Substring>(source)) ?? Regex(verbatim: abbreviation)
    }

    /// Abbreviations by language. Longer ones come first, so "z. B." is replaced before "B.".
    /// Case matters: German "EL" is a tablespoon, Spanish "el" is a word.
    private static let abbreviations: [String: [(String, String)]] = [
        "de": [
            ("z. B.", "zum Beispiel"), ("z.B.", "zum Beispiel"), ("EL", "Esslöffel"), ("TL", "Teelöffel"),
            ("Msp.", "Messerspitze"), ("Pck.", "Päckchen"), ("Pkg.", "Packung"), ("ca.", "circa"),
            ("Min.", "Minuten"), ("Std.", "Stunden"), ("evtl.", "eventuell"), ("ggf.", "gegebenenfalls")
        ],
        "en": [
            ("tbsp", "tablespoons"), ("Tbsp", "tablespoons"), ("tsp", "teaspoons"), ("approx.", "approximately"),
            ("mins", "minutes"), ("min.", "minutes"), ("hrs", "hours"), ("lbs", "pounds"), ("oz", "ounces")
        ],
        "es": [
            ("cdta.", "cucharadita"), ("cda.", "cucharada"), ("aprox.", "aproximadamente"), ("min.", "minutos")
        ],
        "it": [
            ("q.b.", "quanto basta"), ("cucch.", "cucchiaio"), ("ca.", "circa"), ("min.", "minuti")
        ],
        "fr": [
            ("c. à s.", "cuillère à soupe"), ("c. à c.", "cuillère à café"), ("env.", "environ"), ("min.", "minutes")
        ]
    ]
}
