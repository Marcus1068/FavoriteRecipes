import SwiftUI

/// A collapsible list of recipe names in the restore preview.
struct BackupRecipeNames: View {
    let title: LocalizedStringResource
    let names: [String]

    var body: some View {
        DisclosureGroup {
            ForEach(names.enumerated(), id: \.offset) { _, name in
                Text(name.isEmpty ? String(localized: .untitledRecipe) : name)
            }
        } label: {
            LabeledContent {
                Text(names.count, format: .number)
            } label: {
                Text(title)
            }
        }
    }
}
