/// Speaks nothing, for UI tests: no sound, and the Stop button stays until it is tapped.
final class SilentStepSpeaker: StepSpeaking {
    var onFinish: (() -> Void)?

    func speak(_ text: String, language: String?) {}
    func stop() {}
}
