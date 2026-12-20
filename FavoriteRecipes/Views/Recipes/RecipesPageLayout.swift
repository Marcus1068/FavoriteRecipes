import SwiftUI

/// Stacks the Recipes page. Where the screen is too short for it, such as an iPhone in landscape,
/// or the folded iPhone Duo with the keyboard up, the page scrolls instead, so the filter chips,
/// favorites and carousel never slide under the bars.
///
/// It is always the same scroll view, only its content height changes: switching between two
/// containers rebuilt the cards and closed whatever they presented (cooking mode, reading view).
struct RecipesPageLayout<Content: View>: View {
    @Environment(TimerCenter.self) private var timerCenter
    /// Whether the favorites strip is on the page; it needs room of its own.
    let showsFavorites: Bool
    @ViewBuilder let content: Content
    @State private var visibleHeight: CGFloat = 0
    /// 1 at the default text size; the chips, labels and Inspire Me grow with Dynamic Type.
    @ScaledMetric private var textScale: CGFloat = 1

    private var metrics: RecipesPageMetrics {
        RecipesPageMetrics(showsFavorites: showsFavorites, timerCount: timerCenter.timers.count,
                           textScale: textScale)
    }

    /// Too short for the regular sizes (the folded iPhone Duo): the cards and tiles get smaller.
    private var isCompact: Bool { metrics.isCompact(visibleHeight: visibleHeight) }

    /// Below this height the page is laid out at this height and scrolls: room for the chips,
    /// favorites, the smallest carousel and Inspire Me, plus the running timers above them.
    private var minimumHeight: CGFloat { metrics.minimumHeight(compact: isCompact) }

    private var isShort: Bool { visibleHeight < minimumHeight }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) { content }
                .frame(height: visibleHeight > 0 ? max(visibleHeight, minimumHeight) : nil)
                .environment(\.isRecipesPageCompact, isCompact)
        }
        .scrollDisabled(!isShort)
        .scrollIndicatorsHiddenOnTouch()
        .scrollBounceBehavior(.basedOnSize)
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.height
        } action: { height in
            visibleHeight = height
        }
    }
}
