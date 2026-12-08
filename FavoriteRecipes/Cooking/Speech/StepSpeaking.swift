/// Speaks a cooking step aloud. Replaceable, so tests and UI tests run without sound.
protocol StepSpeaking: AnyObject {
    /// Called when the text has been spoken to the end, or was stopped from outside the app.
    var onFinish: (() -> Void)? { get set }

    /// Speaks the text, replacing anything still being spoken.
    /// - Parameter language: A language code such as "de" for the voice; `nil` uses the system voice.
    func speak(_ text: String, language: String?)

    /// Stops speaking at once.
    func stop()
}
