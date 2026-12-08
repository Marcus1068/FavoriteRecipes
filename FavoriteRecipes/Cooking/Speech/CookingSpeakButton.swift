import SwiftUI

/// The speaker button of cooking mode: reads the shown step aloud, or stops reading.
/// Holding it opens a menu to read every step automatically.
struct CookingSpeakButton: View {
    let speech: CookingSpeech
    let step: String

    @AppStorage(CookingSpeechSettings.key) private var readsAutomatically = CookingSpeechSettings.defaultValue

    var body: some View {
        Menu {
            Toggle(isOn: $readsAutomatically) {
                Label(.readStepsAutomatically, systemImage: "text.line.first.and.arrowtriangle.forward")
            }
        } label: {
            Label(
                speech.isSpeaking ? LocalizedStringResource.stopReading : .readStepAloud,
                systemImage: speech.isSpeaking ? "stop.fill" : "speaker.wave.2"
            )
            .labelStyle(.iconOnly)
        } primaryAction: {
            speech.toggle(step)
        }
        .keyboardShortcut("r")
        .help(Text(speech.isSpeaking ? .stopReading : .readStepAloud))
        .accessibilityIdentifier("readStepButton")
    }
}
