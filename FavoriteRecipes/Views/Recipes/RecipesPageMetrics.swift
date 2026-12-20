import CoreGraphics

/// How much height the Recipes page needs, and when it switches to its compact sizes.
///
/// The page is a column of parts with a fixed height (chips, favorites, page dots, Inspire Me,
/// running timers) and the carousel, which takes what is left. Measured on the iPhone Duo.
/// The text-based parts grow with Dynamic Type, so they are multiplied by `textScale`.
///
/// Where the regular sizes don't fit, such as the folded iPhone Duo, the carousel card and the
/// favorite tiles get smaller, so Inspire Me stays on screen instead of below its edge.
nonisolated struct RecipesPageMetrics {
    var showsFavorites: Bool
    var timerCount: Int
    /// The Dynamic Type factor: 1 at the default text size.
    var textScale: CGFloat = 1

    /// Side of a favorite tile, regular and compact.
    static let favoriteSide: CGFloat = 112
    static let compactFavoriteSide: CGFloat = 84
    /// The smallest carousel, regular and compact. The compact card still fits its title and buttons.
    static let carouselMinimum: CGFloat = 220
    static let compactCarouselMinimum: CGFloat = 160

    /// Filter chips (64), page dots (44) and Inspire Me with its padding (68).
    private static let fixedParts: CGFloat = 176
    /// The favorites strip without its tiles: header, spacing and labels under the tiles.
    private static let favoritesChrome: CGFloat = 79

    /// The height the page needs with its regular or compact sizes.
    func minimumHeight(compact: Bool) -> CGFloat {
        let side = compact ? Self.compactFavoriteSide : Self.favoriteSide
        let favorites = showsFavorites ? Self.favoritesChrome + side : 0
        let timers = timerCount > 0 ? 32 + CGFloat(timerCount) * 72 : 0
        let carousel = compact ? Self.compactCarouselMinimum : Self.carouselMinimum
        return (Self.fixedParts + favorites + timers) * textScale + carousel
    }

    /// Whether the page needs its compact sizes to fit `visibleHeight`.
    func isCompact(visibleHeight: CGFloat) -> Bool {
        visibleHeight > 0 && visibleHeight < minimumHeight(compact: false)
    }
}
