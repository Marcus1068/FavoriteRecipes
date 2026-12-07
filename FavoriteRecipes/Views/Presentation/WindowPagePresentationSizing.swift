import SwiftUI

/// The `.page` size, but never taller than the window can show.
///
/// On the Mac, a page-sized sheet is about 760 pt tall whatever the window's height,
/// so in a smaller window it ran past the window's bottom edge.
struct WindowPagePresentationSizing: PresentationSizing {
    /// The tallest the sheet may be, or `nil` for no limit.
    let maximumHeight: CGFloat?

    func proposedSize(for root: PresentationSizingRoot, context: PresentationSizingContext) -> ProposedViewSize {
        var size = PagePresentationSizing.page.proposedSize(for: root, context: context)
        if let maximumHeight, let height = size.height {
            size.height = min(height, maximumHeight)
        }
        return size
    }
}

extension View {
    /// Sizes the sheet like `.page`, but on the Mac no taller than the window it is shown in.
    func windowPagePresentationSizing() -> some View {
        modifier(WindowPageSizing())
    }
}

private struct WindowPageSizing: ViewModifier {
    @Environment(\.sheetHeightLimit) private var sheetHeightLimit

    func body(content: Content) -> some View {
        content.presentationSizing(WindowPagePresentationSizing(maximumHeight: sheetHeightLimit))
    }
}
