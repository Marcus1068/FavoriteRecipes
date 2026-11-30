import Foundation

/// What `IngredientParser` found after an amount: a known unit, a counting word, or neither,
/// plus the text that follows.
struct UnitReading {
    var unit: IngredientUnit?
    /// The unit as written, e.g. "EL" for a tablespoon.
    var unitText: String?
    /// A counting word that is not a measurable unit, e.g. "cloves".
    var otherUnit: String?
    var rest: Substring
}
