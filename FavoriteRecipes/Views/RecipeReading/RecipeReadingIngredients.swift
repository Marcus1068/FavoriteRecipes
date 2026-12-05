import SwiftUI
import QuickLook

/// The ingredients as a list, as a photo, or as a PDF that opens in Quick Look.
struct RecipeReadingIngredients: View {
    let recipe: Recipe
    let content: RecipeReadingContent

    /// The PDF written to a temporary file, so Quick Look can show it.
    @State private var pdfURL: URL?

    var body: some View {
        Section {
            ForEach(content.ingredientLines.indices, id: \.self) { index in
                Label {
                    Text(content.ingredientLines[index])
                } icon: {
                    Image(systemName: "circle.fill")
                        .imageScale(.small)
                        .scaleEffect(0.5)
                        .foregroundStyle(recipe.category.color)
                        .accessibilityHidden(true)
                }
                .accessibilityIdentifier("reading.ingredient")
                .readingAnchor(.ingredient(index))
            }
            if let data = content.ingredientsImageData {
                DownsampledImage(data: data, id: "ingredients-\(recipe.id.uuidString)", maxPointSize: 1_000)
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel(Text(.ingredientsPhotoLabel))
            }
            if let data = content.ingredientsPDFData {
                Button(.openPDF, systemImage: "doc.richtext") { showPDF(data) }
                    .accessibilityIdentifier("reading.openPDF")
            }
        } header: {
            Label(.ingredients, systemImage: "list.bullet")
        }
        .quickLookPreview($pdfURL)
    }

    private func showPDF(_ data: Data) {
        let name = recipe.displayName.replacing("/", with: "-")
        let url = URL.temporaryDirectory.appending(path: "\(name).pdf")
        do {
            try data.write(to: url, options: .atomic)
            pdfURL = url
        } catch {
            pdfURL = nil
        }
    }
}
