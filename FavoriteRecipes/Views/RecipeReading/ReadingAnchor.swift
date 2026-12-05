import SwiftUI

/// A row of the reading view to scroll back to, in the order the rows appear.
enum ReadingAnchor: Hashable, Comparable {
    case ingredient(Int)
    case step(Int)
    case notes
    case source
    case history
}

/// Remembers which rows of the reading view are on screen, so the view can scroll back to the
/// topmost one after the system rebuilt it (unfolding the iPhone Duo).
///
/// A plain class rather than state, so rows scrolling in and out do not redraw the view.
final class ReadingScrollTracker {
    private var visible: Set<ReadingAnchor> = []
    /// Whether the list is scrolled to the very top; then there is nothing to scroll back to.
    private(set) var isAtTop = true
    /// Set once the view started scrolling back, so it does so only once.
    var hasStartedRestore = false
    /// While `false`, changes are not reported: the rebuilt list first shows its top rows,
    /// which must not replace the position to restore.
    var isReporting = false
    /// Called with the new topmost row whenever it changes while reporting.
    var onTopAnchorChange: (ReadingAnchor?) -> Void = { _ in }

    /// The row to scroll back to, or `nil` for the top of the recipe.
    var topAnchor: ReadingAnchor? {
        isAtTop ? nil : visible.min()
    }

    func setVisible(_ anchor: ReadingAnchor, _ isVisible: Bool) {
        if isVisible {
            visible.insert(anchor)
        } else {
            visible.remove(anchor)
        }
        report()
    }

    func setAtTop(_ atTop: Bool) {
        isAtTop = atTop
        report()
    }

    private func report() {
        if isReporting { onTopAnchorChange(topAnchor) }
    }
}

extension EnvironmentValues {
    /// The tracker of the enclosing reading view, if any.
    @Entry var readingScrollTracker: ReadingScrollTracker?
}

/// Marks a row as a place the reading view can scroll back to.
private struct ReadingAnchorModifier: ViewModifier {
    let anchor: ReadingAnchor
    @Environment(\.readingScrollTracker) private var tracker

    func body(content: Content) -> some View {
        content
            .onScrollVisibilityChange(threshold: 0.2) { isVisible in
                tracker?.setVisible(anchor, isVisible)
            }
            // Outermost, so `List` takes it as the row's identity for `scrollTo`.
            .id(anchor)
    }
}

extension View {
    /// Marks this row as a place the reading view can scroll back to.
    func readingAnchor(_ anchor: ReadingAnchor) -> some View {
        modifier(ReadingAnchorModifier(anchor: anchor))
    }
}
