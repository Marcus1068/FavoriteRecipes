import SwiftUI

/// One language in the voice settings: a menu of its voices and a button to hear a sample.
struct SpeechVoiceRow: View {
    let model: SpeechVoiceSettingsModel
    let languageCode: String

    var body: some View {
        HStack {
            Picker(selection: selection) {
                Text(.speechVoiceSystemDefault).tag(String?.none)
                ForEach(model.choices(for: languageCode)) { voice in
                    SpeechVoiceName(voice: voice).tag(Optional(voice.id))
                }
            } label: {
                Text(languageName)
            }

            Button(
                isPreviewing ? LocalizedStringResource.stopReading : .speechVoicePreview,
                systemImage: isPreviewing ? "stop.fill" : "play.circle"
            ) {
                model.togglePreview(languageCode)
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.borderless)
            .help(Text(isPreviewing ? LocalizedStringResource.stopReading : .speechVoicePreview))
            .accessibilityIdentifier("speechVoicePreview.\(languageCode)")
        }
    }

    private var isPreviewing: Bool { model.previewingLanguage == languageCode }

    private var languageName: String {
        Locale.current.localizedString(forLanguageCode: languageCode) ?? languageCode
    }

    private var selection: Binding<String?> {
        Binding(
            get: { model.voice(for: languageCode) },
            set: { model.setVoice($0, for: languageCode) }
        )
    }
}
