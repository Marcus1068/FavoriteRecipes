/// Picks a random recipe for "Inspire Me", avoiding the one already shown.
enum InspirationPicker {
    static func pick<Element: Equatable>(
        from candidates: [Element],
        avoiding current: Element?,
        using generator: inout some RandomNumberGenerator
    ) -> Element? {
        let others = candidates.filter { $0 != current }
        return others.randomElement(using: &generator) ?? candidates.randomElement(using: &generator)
    }

    /// The recipes to pick from. Favorites count only when the user includes them, unless there
    /// are no other recipes: then the favorites are used, so the button never does nothing.
    static func candidates<Element>(regular: [Element], favorites: [Element], includesFavorites: Bool) -> [Element] {
        let pool = includesFavorites ? regular + favorites : regular
        return pool.isEmpty ? favorites : pool
    }

    static func pick<Element: Equatable>(from candidates: [Element], avoiding current: Element?) -> Element? {
        var generator = SystemRandomNumberGenerator()
        return pick(from: candidates, avoiding: current, using: &generator)
    }
}
