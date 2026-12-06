import Foundation

/// The web pages linked from the About tab. Support and website open in the app's
/// language when a translation exists, otherwise in English.
struct AboutLinks {
    /// A two-letter language code, e.g. "de".
    let language: String

    init(language: String = Bundle.main.preferredLocalizations.first ?? "en") {
        self.language = String(language.prefix(2))
    }

    /// Languages with their own support page and website.
    private static let translated: Set<String> = ["de", "es", "it", "fr"]

    private var isTranslated: Bool { Self.translated.contains(language) }

    /// The source code on GitHub.
    var sourceCode: URL? {
        URL(string: "https://github.com/Marcus1068/FavoriteRecipes")
    }

    /// The support page: `SUPPORT.md`, or `SUPPORT.de.md` and so on.
    var support: URL? {
        let file = isTranslated ? "SUPPORT.\(language).md" : "SUPPORT.md"
        return sourceCode?.appending(path: "blob/main/\(file)")
    }

    /// The marketing website, with a page per language.
    var website: URL? {
        let base = URL(string: "https://marcus1068.github.io/FavoriteRecipes/")
        return isTranslated ? base?.appending(path: "\(language)/") : base
    }
}
