import Foundation
import Observation

/// Reads cooking steps aloud: on request with the speaker button, or each step as it is shown
/// when "Read Steps Automatically" is on.
@MainActor
@Observable
final class CookingSpeech {
    private(set) var isSpeaking = false

    /// The language the recipe is written in, so an Italian recipe gets an Italian voice.
    let language: String?
    @ObservationIgnored private let speaker: any StepSpeaking

    init(steps: [String], speaker: (any StepSpeaking)? = nil) {
        language = SpeechText.language(of: steps)
        // Created here, because default argument values are not main actor isolated.
        self.speaker = speaker ?? (UITestSupport.isActive ? SilentStepSpeaker() : SystemStepSpeaker())
        self.speaker.onFinish = { [weak self] in self?.isSpeaking = false }
    }

    /// The speaker button: reads the step, or stops reading.
    func toggle(_ step: String) {
        if isSpeaking {
            stop()
        } else {
            speak(step)
        }
    }

    func speak(_ step: String) {
        let text = SpeechText.spoken(step, language: language)
        guard !text.isEmpty else { return }
        isSpeaking = true
        speaker.speak(text, language: language)
    }

    func stop() {
        speaker.stop()
        isSpeaking = false
    }

    /// Another step is shown: what was being read no longer fits, so it stops,
    /// or the new step is read when steps are read automatically.
    func stepChanged(to step: String, readsAutomatically: Bool) {
        if readsAutomatically {
            speak(step)
        } else {
            stop()
        }
    }
}
