import Foundation

/// A voice installed on the device that can read the cooking steps.
nonisolated struct SpeechVoiceOption: Identifiable, Equatable {
    /// The system's voice identifier.
    let id: String
    let name: String
    /// A BCP 47 code such as "de-DE".
    let language: String
    let quality: SpeechVoiceQuality

    /// The language part of `language`, such as "de".
    var languageCode: String {
        String(language.split(separator: "-").first ?? Substring(language))
    }

    /// The voices for one language, the most natural first and then by name.
    static func choices(for languageCode: String, from voices: [SpeechVoiceOption]) -> [SpeechVoiceOption] {
        voices
            .filter { $0.languageCode == languageCode }
            .sorted { lhs, rhs in
                lhs.quality != rhs.quality
                    ? lhs.quality > rhs.quality
                    : lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
            }
    }
}
