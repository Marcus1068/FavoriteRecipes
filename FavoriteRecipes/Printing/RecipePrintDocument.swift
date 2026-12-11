import Foundation

/// A recipe as an HTML page for printing: photo, name, facts, ingredients, steps, notes and source.
///
/// The print system lays HTML out over as many pages as needed, so long recipes just continue
/// on the next page. Images are embedded as data, the page loads nothing from the network.
struct RecipePrintDocument {
    let recipe: Recipe
    /// JPEG of the recipe photo, or `nil` to leave it out.
    var photoJPEG: Data?
    /// JPEGs of the ingredients: the ingredients photo, or the pages of the ingredients PDF.
    var ingredientImagesJPEG: [Data] = []

    var html: String {
        let content = RecipeReadingContent(recipe: recipe)
        var body = ""

        if let photoJPEG {
            body += "<img class=\"photo\" src=\"\(Self.dataURI(photoJPEG))\">"
        }
        body += "<h1>\(Self.escape(recipe.displayName))</h1>"
        body += "<p class=\"meta\">\(Self.escape(metaLine))</p>"
        if !facts.isEmpty {
            body += "<p class=\"facts\">\(facts.map(Self.escape).joined(separator: " &nbsp;·&nbsp; "))</p>"
        }

        if content.hasIngredients {
            body += "<h2>\(Self.escape(String(localized: .ingredients)))</h2>"
            if !content.ingredientLines.isEmpty {
                body += "<ul>" + content.ingredientLines.map { "<li>\(Self.escape($0))</li>" }.joined() + "</ul>"
            }
            for image in ingredientImagesJPEG {
                body += "<img class=\"ingredients\" src=\"\(Self.dataURI(image))\">"
            }
        }

        if !content.steps.isEmpty {
            body += "<h2>\(Self.escape(String(localized: .instructions)))</h2>"
            body += "<ol>" + content.steps.map { "<li>\(Self.escape($0))</li>" }.joined() + "</ol>"
        }

        if let notes = content.notes {
            body += "<h2>\(Self.escape(String(localized: .notes)))</h2>"
            body += "<p>\(Self.escape(notes))</p>"
        }

        if let url = recipe.sourceURL {
            let label = Self.escape(String(localized: .source))
            body += "<p class=\"source\">\(label): \(Self.escape(url.absoluteString))</p>"
        }

        return """
        <!DOCTYPE html><html><head><meta charset="utf-8"><style>\(Self.style)</style></head>\
        <body>\(body)</body></html>
        """
    }

    /// Category, rating as stars and tags.
    private var metaLine: String {
        var parts = ["\(recipe.category.icon) \(String(localized: recipe.category.localizedName))"]
        if recipe.rating > 0 {
            let stars = min(max(recipe.rating, 0), 5)
            parts.append(String(repeating: "★", count: stars) + String(repeating: "☆", count: 5 - stars))
        }
        if !recipe.tags.isEmpty {
            parts.append(recipe.tags.map { "#\($0)" }.joined(separator: " "))
        }
        return parts.joined(separator: "  ·  ")
    }

    /// Servings and times, e.g. "Servings: 2", "Prep Time: 20 min".
    private var facts: [String] {
        var facts: [String] = []
        if let servings = recipe.servings {
            facts.append("\(String(localized: .servings)): \(servings.formatted())")
        }
        if let prep = recipe.prepMinutes {
            facts.append("\(String(localized: .prepTime)): \(Self.duration(prep))")
        }
        if let cook = recipe.cookMinutes {
            facts.append("\(String(localized: .cookTime)): \(Self.duration(cook))")
        }
        return facts
    }

    private static func duration(_ minutes: Int) -> String {
        Duration.seconds(minutes * 60).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated))
    }

    /// Makes text safe to place in HTML; line breaks stay line breaks.
    nonisolated static func escape(_ text: String) -> String {
        text.replacing("&", with: "&amp;")
            .replacing("<", with: "&lt;")
            .replacing(">", with: "&gt;")
            .replacing("\"", with: "&quot;")
            .replacing("\n", with: "<br>")
    }

    private static func dataURI(_ jpeg: Data) -> String {
        "data:image/jpeg;base64,\(jpeg.base64EncodedString())"
    }

    private static let style = """
    body { font-family: -apple-system, "Helvetica Neue", sans-serif; font-size: 11pt; line-height: 1.4; color: #111; }
    img.photo { display: block; width: 100%; height: 3in; object-fit: cover; border-radius: 10pt; margin-bottom: 12pt; }
    img.ingredients { display: block; max-width: 100%; max-height: 6in; margin: 6pt 0; }
    h1 { font-size: 22pt; margin: 0 0 2pt 0; }
    h2 { font-size: 14pt; margin: 16pt 0 6pt 0; padding-bottom: 2pt; border-bottom: 0.5pt solid #bbb; }
    p.meta { color: #555; margin: 0 0 4pt 0; }
    p.facts { margin: 4pt 0 0 0; }
    ul, ol { padding-left: 18pt; margin: 0; }
    li { margin: 3pt 0; }
    p.source { color: #555; font-size: 9pt; margin-top: 18pt; word-break: break-all; }
    """
}
