/// A showcase text in every language the app is translated into (see `ShowcaseData`).
struct ShowcaseLocalized<Value> {
    let english: Value
    let german: Value
    let spanish: Value
    let italian: Value
    let french: Value

    init(en english: Value, de german: Value, es spanish: Value, it italian: Value, fr french: Value) {
        self.english = english
        self.german = german
        self.spanish = spanish
        self.italian = italian
        self.french = french
    }

    /// The same value in every language, for names like "Pizza Margherita".
    init(_ value: Value) {
        self.init(en: value, de: value, es: value, it: value, fr: value)
    }

    /// The value for a two-letter language code; English for any other language.
    func callAsFunction(_ language: String) -> Value {
        switch language {
        case "de": german
        case "es": spanish
        case "it": italian
        case "fr": french
        default: english
        }
    }
}
