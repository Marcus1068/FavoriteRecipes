import Foundation

/// The voice chosen for each language and the speaking rate, kept in the user defaults.
nonisolated struct SpeechVoicePreferences {
    static let voicesKey = "cookingSpeechVoices"
    static let rateKey = "cookingSpeechRate"
    /// The system's normal rate.
    static let defaultRate = 0.5
    /// From clearly slower than normal to a little faster; the extremes are hard to follow.
    static let rateRange = 0.3...0.6

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var rate: Double {
        get {
            guard defaults.object(forKey: Self.rateKey) != nil else { return Self.defaultRate }
            return defaults.double(forKey: Self.rateKey).clamped(to: Self.rateRange)
        }
        nonmutating set { defaults.set(newValue.clamped(to: Self.rateRange), forKey: Self.rateKey) }
    }

    /// The voice chosen for a language such as "de", or `nil` for the system voice.
    func voiceIdentifier(for languageCode: String) -> String? {
        voices[languageCode]
    }

    func setVoiceIdentifier(_ identifier: String?, for languageCode: String) {
        var voices = voices
        voices[languageCode] = identifier
        defaults.set(voices, forKey: Self.voicesKey)
    }

    /// The voice to read a recipe in this language with: the chosen one while it is still installed,
    /// otherwise `nil`, so the system voice for the language is used.
    func voiceIdentifier(forRecipeLanguage language: String?, installed: [SpeechVoiceOption]) -> String? {
        guard let code = language?.split(separator: "-").first.map(String.init),
              let chosen = voiceIdentifier(for: code),
              installed.contains(where: { $0.id == chosen }) else { return nil }
        return chosen
    }

    /// The request for a step, with the chosen voice and rate.
    func request(for text: String, language: String?, installed: [SpeechVoiceOption]) -> SpeechRequest {
        SpeechRequest(
            text: text, language: language,
            voiceIdentifier: voiceIdentifier(forRecipeLanguage: language, installed: installed),
            rate: rate
        )
    }

    private var voices: [String: String] {
        defaults.dictionary(forKey: Self.voicesKey) as? [String: String] ?? [:]
    }
}

private extension Double {
    nonisolated func clamped(to range: ClosedRange<Double>) -> Double {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
