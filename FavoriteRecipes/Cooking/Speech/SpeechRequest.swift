/// What to speak and how: the text, the recipe's language, the chosen voice and the speaking rate.
nonisolated struct SpeechRequest: Equatable {
    let text: String
    /// A language code such as "de"; `nil` uses the system language.
    let language: String?
    /// The voice chosen in Options; `nil` uses the system voice for the language.
    let voiceIdentifier: String?
    /// The speaking rate, from `SpeechVoicePreferences.rateRange`.
    let rate: Double
}
