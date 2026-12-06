import Foundation

/// Finds the main action of a cooking step from its words, in English, German, Spanish,
/// Italian and French. Patterns match the step folded to lowercase without accents.
nonisolated enum CookingActionClassifier {
    /// The step's main action, or nil when no known action is mentioned.
    /// The oven wins whenever it is mentioned, because it runs for the whole step;
    /// otherwise the action mentioned first. A step that names no action but a temperature,
    /// such as "Cuoci a 250 °C", is taken as baking.
    static func action(in step: String) -> CookingAction? {
        let text = fold(step)
        if firstMatch(of: .oven, in: text) != nil { return .oven }

        var best: (action: CookingAction, offset: Int)?
        for action in CookingAction.allCases {
            guard let offset = firstMatch(of: action, in: text) else { continue }
            if let current = best, current.offset <= offset { continue }
            best = (action, offset)
        }
        if let best { return best.action }
        return text.firstMatch(of: temperaturePattern) != nil ? .oven : nil
    }

    /// An oven temperature in the step, such as "180 °C" or "350 °F".
    static func ovenTemperature(in step: String) -> String? {
        let text = fold(step)
        guard let match = text.firstMatch(of: temperaturePattern) else { return nil }
        let degrees = match.output.1
        if let scale = match.output.2 ?? match.output.3 {
            return "\(degrees) °\(scale.uppercased())"
        }
        // "Grad", "grados", "gradi" and "degrés" are Celsius; plain "degrees" could be either.
        return match.output.4 != nil ? "\(degrees) °C" : "\(degrees)°"
    }

    // MARK: - Matching

    private static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }

    private static func firstMatch(of action: CookingAction, in text: String) -> Int? {
        guard let pattern = patterns[action], let match = text.firstMatch(of: pattern) else { return nil }
        return text.distance(from: text.startIndex, to: match.range.lowerBound)
    }

    private static let patterns: [CookingAction: Regex<AnyRegexOutput>] = {
        var result: [CookingAction: Regex<AnyRegexOutput>] = [:]
        for (action, words) in CookingActionWords.all {
            // Words are written folded; "\w*" in them allows prefixes and endings.
            let alternatives = words.joined(separator: "|")
            if let regex = try? Regex("\\b(?:\(alternatives))\\b") {
                result[action] = regex
            }
        }
        return result
    }()

    private static let temperaturePattern =
        #/(\d{2,3})\s*(?:°\s*([cf])\b|º\s*([cf])\b|(grad|grados|gradi|degres)\b|degrees?\b|°)/#
}
