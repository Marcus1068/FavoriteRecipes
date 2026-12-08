import AVFoundation

extension SpeechVoiceOption {
    /// The voices installed on this device, without novelty voices such as "Bubbles"
    /// and without Personal Voice, which needs its own permission.
    static func installed() -> [SpeechVoiceOption] {
        AVSpeechSynthesisVoice.speechVoices()
            .filter { !$0.voiceTraits.contains(.isNoveltyVoice) && !$0.voiceTraits.contains(.isPersonalVoice) }
            .map { voice in
                SpeechVoiceOption(
                    id: voice.identifier, name: voice.name, language: voice.language, quality: .init(voice.quality)
                )
            }
    }
}

private extension SpeechVoiceQuality {
    init(_ quality: AVSpeechSynthesisVoiceQuality) {
        switch quality {
        case .premium:  self = .premium
        case .enhanced: self = .enhanced
        default:        self = .standard
        }
    }
}
