import SwiftUI

/// A recipe file shown read-only: photo, name, rating, facts, ingredients, steps and notes.
struct RecipeFilePreview: View {
    let file: RecipeFile

    var body: some View {
        List {
            if let data = file.recipeImageData, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 220)
                    .clipped()
                    .listRowInsets(EdgeInsets())
                    .accessibilityHidden(true)
            }

            Section {
                RecipeFileHeader(file: file)
            }

            RecipeFileFacts(file: file)

            if !ingredientLines.isEmpty || ingredientsImage != nil {
                Section {
                    ForEach(ingredientLines.enumerated(), id: \.offset) { _, line in
                        Text(line)
                    }
                    if let ingredientsImage {
                        Image(uiImage: ingredientsImage)
                            .resizable()
                            .scaledToFit()
                            .accessibilityHidden(true)
                    }
                } header: {
                    Label(.ingredients, systemImage: "list.bullet")
                }
            }

            if !steps.isEmpty {
                Section {
                    ForEach(steps.enumerated(), id: \.offset) { index, step in
                        HStack(alignment: .firstTextBaseline) {
                            Text(index + 1, format: .number)
                                .bold()
                                .foregroundStyle(.secondary)
                            Text(step)
                        }
                    }
                } header: {
                    Label(.instructions, systemImage: "list.number")
                }
            }

            if let notes = Self.trimmed(file.notes) {
                Section {
                    Text(notes)
                } header: {
                    Label(.notes, systemImage: "note.text")
                }
            }
        }
    }

    private var ingredientLines: [String] {
        Self.lines(file.ingredientsType == "text" ? file.ingredientsText : nil)
    }

    private var ingredientsImage: UIImage? {
        guard file.ingredientsType == "photo" else { return nil }
        return file.ingredientsImageData.flatMap(UIImage.init(data:))
    }

    private var steps: [String] { Self.lines(file.instructions) }

    /// Non-empty lines without list markers such as "-" or "•".
    private static func lines(_ text: String?) -> [String] {
        (text ?? "").split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .map { $0.trimmingPrefix(/[-•*]\s*/) }
            .map(String.init)
            .filter { !$0.isEmpty }
    }

    private static func trimmed(_ text: String?) -> String? {
        let value = text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return value.isEmpty ? nil : value
    }
}
