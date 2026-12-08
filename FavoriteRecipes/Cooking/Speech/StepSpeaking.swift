/// Speaks a cooking step aloud. Replaceable, so tests and UI tests run without sound.
protocol StepSpeaking: AnyObject {
    /// Called when the text has been spoken to the end, or was stopped from outside the app.
    var onFinish: (() -> Void)? { get set }

    /// Speaks the request's text, replacing anything still being spoken.
    func speak(_ request: SpeechRequest)

    /// Stops speaking at once.
    func stop()
}
