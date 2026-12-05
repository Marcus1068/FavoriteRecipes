import SwiftUI

/// The part of the reading list's scroll geometry that `RecipeReadingView` acts on.
struct ReadingScrollGeometry: Equatable {
    /// Scrolled to the very top (the offset starts above zero by the top inset).
    let isAtTop: Bool
    /// The content is laid out and taller than the screen.
    let canScroll: Bool

    init(_ geometry: ScrollGeometry) {
        let insets = geometry.contentInsets
        isAtTop = geometry.contentOffset.y <= -insets.top + 1
        canScroll = geometry.contentSize.height + insets.top + insets.bottom > geometry.containerSize.height
    }
}
