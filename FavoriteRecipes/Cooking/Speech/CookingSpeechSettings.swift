/// The setting that reads each cooking step aloud as soon as it is shown. Off by default,
/// so cooking mode never starts talking unexpectedly.
nonisolated enum CookingSpeechSettings {
    static let key = "cookingReadsStepsAloud"
    static let defaultValue = false
}
