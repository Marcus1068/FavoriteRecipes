import Foundation
import Observation

/// The voice settings in Options: a voice per language, the speaking rate, and a sample to try them.
@MainActor
@Observable
final class SpeechVoiceSettingsModel {
    /// The languages that have at least one voice on this device, the app's language first.
    let languageCodes: [String]
    /// The language whose sample is being spoken, to show its Stop button.
    private(set) var previewingLanguage: String?

    private let voices: [SpeechVoiceOption]
    @ObservationIgnored private let preferences: SpeechVoicePreferences
    @ObservationIgnored private let speaker: any StepSpeaking
    /// Mirrors the stored values, so the views update when they change.
    private var chosenVoices: [String: String?] = [:]
    private var storedRate: Double

    init(
        voices: [SpeechVoiceOption],
        preferences: SpeechVoicePreferences = SpeechVoicePreferences(),
        speaker: (any StepSpeaking)? = nil,
        appLanguage: String? = Locale.current.language.languageCode?.identifier
    ) {
        self.voices = voices
        self.preferences = preferences
        // Created here, because default argument values are not main actor isolated.
        self.speaker = speaker ?? (UITestSupport.isActive ? SilentStepSpeaker() : SystemStepSpeaker())
        storedRate = preferences.rate
        let available = SpeechSample.languageCodes.filter { code in voices.contains { $0.languageCode == code } }
        languageCodes = available.filter { $0 == appLanguage } + available.filter { $0 != appLanguage }
        self.speaker.onFinish = { [weak self] in self?.previewingLanguage = nil }
    }

    func choices(for languageCode: String) -> [SpeechVoiceOption] {
        SpeechVoiceOption.choices(for: languageCode, from: voices)
    }

    /// The chosen voice, or `nil` for the system voice; a voice that is no longer installed counts as `nil`.
    func voice(for languageCode: String) -> String? {
        let chosen = chosenVoices[languageCode] ?? preferences.voiceIdentifier(for: languageCode)
        return choices(for: languageCode).contains { $0.id == chosen } ? chosen : nil
    }

    func setVoice(_ identifier: String?, for languageCode: String) {
        preferences.setVoiceIdentifier(identifier, for: languageCode)
        chosenVoices[languageCode] = .some(identifier)
        preview(languageCode)
    }

    var rate: Double {
        get { storedRate }
        set {
            preferences.rate = newValue
            storedRate = preferences.rate
        }
    }

    /// Speaks the sample sentence with the language's voice and the rate, or stops it.
    func togglePreview(_ languageCode: String) {
        if previewingLanguage == languageCode {
            stopPreview()
        } else {
            preview(languageCode)
        }
    }

    func preview(_ languageCode: String) {
        previewingLanguage = languageCode
        speaker.speak(SpeechRequest(
            text: SpeechSample.sentence(for: languageCode), language: languageCode,
            voiceIdentifier: voice(for: languageCode), rate: rate
        ))
    }

    func stopPreview() {
        speaker.stop()
        previewingLanguage = nil
    }
}
