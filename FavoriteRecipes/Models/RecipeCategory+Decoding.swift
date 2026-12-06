import Foundation

extension RecipeCategory {
    /// The category used when a stored value names a category this version doesn't know,
    /// for example one added by a newer version of the app on another device.
    static let fallback: RecipeCategory = .meat

    /// Reads the stored raw value like the standard implementation, but falls back to
    /// `fallback` for unknown values instead of failing, so a category added in a later
    /// version never makes a recipe unreadable.
    init(from decoder: any Decoder) throws {
        let rawValue = try decoder.singleValueContainer().decode(String.self)
        self = RecipeCategory(rawValue: rawValue) ?? Self.fallback
    }
}
