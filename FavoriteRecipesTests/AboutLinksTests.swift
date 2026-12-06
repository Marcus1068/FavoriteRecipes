import Foundation
import Testing
@testable import FavoriteRecipes

/// The About tab links to the support page and website in the app's language.
struct AboutLinksTests {
    @Test func englishUsesThePagesWithoutALanguage() {
        let links = AboutLinks(language: "en")
        #expect(links.support?.absoluteString == "https://github.com/Marcus1068/FavoriteRecipes/blob/main/SUPPORT.md")
        #expect(links.website?.absoluteString == "https://marcus1068.github.io/FavoriteRecipes/")
    }

    @Test(arguments: ["de", "es", "it", "fr"])
    func translatedLanguagesHaveTheirOwnPages(language: String) {
        let links = AboutLinks(language: language)
        #expect(links.support?.absoluteString
            == "https://github.com/Marcus1068/FavoriteRecipes/blob/main/SUPPORT.\(language).md")
        #expect(links.website?.absoluteString == "https://marcus1068.github.io/FavoriteRecipes/\(language)/")
    }

    @Test func regionalCodesAndOtherLanguagesWork() {
        #expect(AboutLinks(language: "de-AT").website?.absoluteString
            == "https://marcus1068.github.io/FavoriteRecipes/de/")
        #expect(AboutLinks(language: "ja").support?.absoluteString.hasSuffix("/SUPPORT.md") == true)
    }

    @Test func sourceCodeIsTheRepository() {
        #expect(AboutLinks(language: "fr").sourceCode?.absoluteString
            == "https://github.com/Marcus1068/FavoriteRecipes")
    }
}
