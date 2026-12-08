import SwiftUI

/// A voice's name in the voice menu, with its quality when it is better than standard.
struct SpeechVoiceName: View {
    let voice: SpeechVoiceOption

    var body: some View {
        if let quality = voice.quality.label {
            Text(.speechVoiceNameQuality(voice.name, String(localized: quality)))
        } else {
            Text(voice.name)
        }
    }
}
