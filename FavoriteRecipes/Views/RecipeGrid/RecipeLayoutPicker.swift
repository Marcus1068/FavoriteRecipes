import SwiftUI

/// Carousel or grid, as a segmented control in the toolbar (Mac only).
struct RecipeLayoutPicker: View {
    @Binding var layout: RecipeLayout

    var body: some View {
        Picker(.recipeLayout, selection: $layout) {
            ForEach(RecipeLayout.allCases) { layout in
                Label(layout.localizedName, systemImage: layout.systemImage)
                    .labelStyle(.iconOnly)
                    .tag(layout)
            }
        }
        .pickerStyle(.segmented)
        .fixedSize()
        .help(Text(.recipeLayout))
        .accessibilityIdentifier("layoutPicker")
    }
}
