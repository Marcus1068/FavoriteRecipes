import SwiftUI

extension EnvironmentValues {
    /// How tall a sheet in this window may be, or `nil` where that isn't measured.
    @Entry var sheetHeightLimit: CGFloat?
}

extension View {
    /// On the Mac, measures the room below the window's toolbar and hands it to the sheets
    /// presented in this window, so `windowPagePresentationSizing()` keeps them inside it.
    /// A sheet takes the limit when it opens; it keeps its size if the window changes later.
    func measuresSheetHeightLimit() -> some View {
        #if targetEnvironment(macCatalyst)
        modifier(SheetHeightLimitReader())
        #else
        self
        #endif
    }
}

#if targetEnvironment(macCatalyst)
private struct SheetHeightLimitReader: ViewModifier {
    /// Space left free below the sheet.
    private static let bottomMargin: CGFloat = 12

    @State private var limit: CGFloat?

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.height - Self.bottomMargin
            } action: { height in
                limit = height
            }
            .environment(\.sheetHeightLimit, limit)
    }
}
#endif
