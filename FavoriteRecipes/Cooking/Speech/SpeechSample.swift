/// The languages the voice settings offer, with a sentence to try a voice.
/// The sentences are spoken in their own language, not in the app's, so they are not localized.
nonisolated enum SpeechSample {
    static let languageCodes = ["de", "en", "es", "fr", "it"]

    static func sentence(for languageCode: String) -> String {
        switch languageCode {
        case "de": "Die Zwiebeln fein hacken und in etwas Butter goldbraun anbraten."
        case "es": "Pica la cebolla finamente y sofríela en un poco de mantequilla hasta que esté dorada."
        case "fr": "Hachez finement les oignons et faites-les dorer dans un peu de beurre."
        case "it": "Trita finemente la cipolla e falla rosolare in un po' di burro finché è dorata."
        default:   "Finely chop the onions and fry them in a little butter until golden."
        }
    }
}
