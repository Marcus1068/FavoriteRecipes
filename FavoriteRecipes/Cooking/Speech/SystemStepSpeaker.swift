import AVFoundation

/// Speaks with the system voices, on the device and without a network connection.
/// Music or a podcast playing at the same time is lowered or paused while a step is read.
final class SystemStepSpeaker: NSObject, StepSpeaking {
    var onFinish: (() -> Void)?

    private let synthesizer = AVSpeechSynthesizer()
    /// The utterance being spoken; a cancelled earlier one must not report the new one as finished.
    private var current: ObjectIdentifier?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ request: SpeechRequest) {
        synthesizer.stopSpeaking(at: .immediate)
        activateAudioSession()
        let utterance = AVSpeechUtterance(string: request.text)
        // The chosen voice, or the system voice for the recipe's language.
        utterance.voice = request.voiceIdentifier.flatMap(AVSpeechSynthesisVoice.init(identifier:))
            ?? AVSpeechSynthesisVoice(language: request.language)
        utterance.rate = Float(request.rate)
        current = ObjectIdentifier(utterance)
        synthesizer.speak(utterance)
    }

    func stop() {
        current = nil
        synthesizer.stopSpeaking(at: .immediate)
    }

    /// An utterance ended, by itself or cancelled. Gives the audio back to other apps once nothing is left.
    fileprivate func ended(_ id: ObjectIdentifier) {
        if id == current {
            current = nil
            onFinish?()
        }
        if current == nil {
            deactivateAudioSession()
        }
    }

    private func activateAudioSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(
            .playback, mode: .spokenAudio, options: [.duckOthers, .interruptSpokenAudioAndMixWithOthers]
        )
        try? session.setActive(true)
    }

    private func deactivateAudioSession() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}

extension SystemStepSpeaker: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in self.ended(id) }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in self.ended(id) }
    }
}
