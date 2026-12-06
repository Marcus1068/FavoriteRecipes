import Foundation
import PDFKit
import Testing
@testable import FavoriteRecipes

struct RecipePrintDocumentTests {
    private func makeRecipe() -> Recipe {
        let recipe = Recipe(name: "Fish & <Chips>", category: .fish)
        recipe.ingredientsText = "500 g Kabeljau\n2 Eier"
        recipe.instructions = "Fisch panieren.\nIn Öl ausbacken."
        recipe.notes = "Mit Zitrone servieren."
        recipe.servings = 2
        recipe.rating = 4
        return recipe
    }

    @Test func containsAllSections() {
        let html = RecipePrintDocument(recipe: makeRecipe()).html
        #expect(html.contains("<li>500 g Kabeljau</li>"))
        #expect(html.contains("<ol>"))
        #expect(html.contains("Mit Zitrone servieren."))
        #expect(html.contains("★★★★☆"))
        #expect(!html.contains("<img"))
    }

    @Test func escapesText() {
        let html = RecipePrintDocument(recipe: makeRecipe()).html
        #expect(html.contains("Fish &amp; &lt;Chips&gt;"))
        #expect(!html.contains("<Chips>"))
    }

    @Test func embedsPhotoAsData() {
        let html = RecipePrintDocument(recipe: makeRecipe(), photoJPEG: Data([0xFF, 0xD8])).html
        #expect(html.contains("src=\"data:image/jpeg;base64,/9g=\""))
    }

    @Test func rendersPDFPages() async throws {
        let data = await RecipePrinter.pdfData(for: makeRecipe())
        let pdf = try #require(PDFDocument(data: data))
        #expect(pdf.pageCount >= 1)
        #expect(pdf.string?.contains("Kabeljau") == true)
    }
}
