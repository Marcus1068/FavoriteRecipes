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
    /// On the Mac, shows the scroll bars briefly when the view appears, so it is clear at once
    /// that the content goes on, even with a trackpad, where they otherwise appear only while scrolling.
    func flashesScrollBarsOnMac() -> some View {
        #if targetEnvironment(macCatalyst)
        modifier(ScrollBarFlash())
        #else
        self
        #endif
    }

    func scrollIndicatorsHiddenOnTouch() -> some View {
        #if targetEnvironment(macCatalyst)
        scrollIndicators(.automatic)
        #else
        scrollIndicators(.hidden)
        #endif
    }
}

#if targetEnvironment(macCatalyst)
/// Flashes the scroll bars once, shortly after the view appears.
///
/// `scrollIndicatorsFlash(onAppear:)` showed nothing on the Mac: it fires before the view is on screen.
private struct ScrollBarFlash: ViewModifier {
    @State private var flashes = 0

    func body(content: Content) -> some View {
        content
            .scrollIndicatorsFlash(trigger: flashes)
            .task {
                try? await Task.sleep(for: .milliseconds(600))
                flashes += 1
            }
    }
}
#endif
