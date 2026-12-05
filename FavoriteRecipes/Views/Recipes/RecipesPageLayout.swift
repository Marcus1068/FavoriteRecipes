import SwiftUI

/// Stacks the Recipes page. Where the screen is short, such as an iPhone in landscape, the page
/// scrolls instead, so the filter chips, favorites and carousel never slide under the bars.
struct RecipesPageLayout<Content: View>: View {
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @ViewBuilder let content: Content

    var body: some View {
        if verticalSizeClass == .compact {
            ScrollView {
                VStack(spacing: 0) { content }
            }
            .scrollIndicators(.hidden)
        } else {
            VStack(spacing: 0) { content }
        }
    }
}
