import Foundation

/// Finds the supermarket aisle for an ingredient from its name, in German, English, Spanish,
/// Italian and French.
///
/// Names are compared word by word with the keywords of every aisle, and the longest keyword wins,
/// so "Tomatenmark" goes to the pantry rather than to the vegetables and "Kokosmilch" rather than
/// to the dairy. A keyword also matches at the end of a compound word ("Kirschtomaten",
/// "Schweineschnitzel") and with a short plural ending ("onions", "Zwiebeln").
nonisolated enum ShoppingAisleClassifier {

    /// The aisle for an ingredient name; `.other` when no keyword matches.
    static func aisle(for name: String) -> ShoppingAisle {
        let folded = fold(name)
        let words = folded.split { !$0.isLetter }.map(String.init)
        if words.contains(where: isFrozenMarker) { return .frozen }
        var best: (aisle: ShoppingAisle, score: Int)?
        for (keyword, aisle) in keywords {
            guard let score = score(of: keyword, in: folded, words: words) else { continue }
            if score > best?.score ?? 0 { best = (aisle, score) }
        }
        return best?.aisle ?? .other
    }

    /// How well a keyword matches; `nil` when it doesn't. Longer keywords score higher, and a match
    /// at the end of a word beats one at its start, because German names its thing last.
    private static func score(of keyword: String, in name: String, words: [String]) -> Int? {
        if keyword.contains(where: { !$0.isLetter }) {
            return name.contains(keyword) ? keyword.count * 2 + 1 : nil
        }
        var best: Int?
        for word in words {
            guard let range = word.range(of: keyword, options: .backwards) else { continue }
            let leading = word.distance(from: word.startIndex, to: range.lowerBound)
            let trailing = word.distance(from: range.upperBound, to: word.endIndex)
            // A plural or inflected ending, at most two letters ("-en", "-es", "-s").
            guard trailing <= 2 else { continue }
            // Short keywords ("ei", "ol") only stand for a whole word, not a part of a longer one.
            if keyword.count <= 3 && leading > 0 { continue }
            let score = keyword.count * 2 + (trailing == 0 ? 1 : 0)
            best = max(best ?? 0, score)
        }
        return best
    }

    /// "TK" on its own, or a word that starts with one of the frozen markers ("Tiefkühlspinat").
    private static func isFrozenMarker(_ word: String) -> Bool {
        frozenMarkers.contains { marker in
            marker.count <= 3 ? word == marker : word.hasPrefix(marker)
        }
    }

    private static let frozenMarkers = ShoppingAisleKeywords.frozenMarkers.map(fold)

    /// Lowercased and without accents, as the shopping list compares names.
    static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }

    /// Every keyword, folded, with its aisle.
    private static let keywords: [(String, ShoppingAisle)] = ShoppingAisleKeywords.all.flatMap { aisle, words in
        words.map { (fold($0), aisle) }
    }
}
