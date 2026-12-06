import SwiftUI

/// Room below a horizontal row for the Mac's scroll bar, so it doesn't cover the row's bottom edge.
enum ScrollBarSpace {
    static var horizontal: CGFloat {
        #if targetEnvironment(macCatalyst)
        10
        #else
        0
        #endif
    }
}

extension View {
    /// Hides scroll indicators on iPhone and iPad, where swiping shows there is more.
    ///
    /// On the Mac they follow the system's "Show scroll bars" setting: with a mouse and no
    /// swipe gesture, a scroll bar is often the only hint that a row or page goes on.
    func scrollIndicatorsHiddenOnTouch() -> some View {
        #if targetEnvironment(macCatalyst)
        scrollIndicators(.automatic)
        #else
        scrollIndicators(.hidden)
        #endif
    }
}
