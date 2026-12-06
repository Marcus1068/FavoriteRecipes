import SwiftUI

/// Name, rating and tags of a recipe file.
struct RecipeFileHeader: View {
    let file: RecipeFile

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(file.name)
                .font(.title.bold())
            if file.rating > 0 {
                Text(String(repeating: "★", count: min(file.rating, 5)))
                    .foregroundStyle(.yellow)
                    .accessibilityLabel(Text(.ratingStars(file.rating)))
            }
            if !file.tags.isEmpty {
                Text(file.tags.map { "#\($0)" }.joined(separator: " "))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
