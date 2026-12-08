import SwiftUI

/// Options › Voice and Speed: the speaking rate and a voice for each language a recipe can be in.
struct SpeechVoiceSettingsView: View {
    @State private var model = SpeechVoiceSettingsModel(voices: SpeechVoiceOption.installed())

    var body: some View {
        List {
            Section {
                Slider(value: $model.rate, in: SpeechVoicePreferences.rateRange) {
                    Text(.speechRate)
                } minimumValueLabel: {
                    Image(systemName: "tortoise")
                        .accessibilityLabel(Text(.speechRateSlow))
                } maximumValueLabel: {
                    Image(systemName: "hare")
                        .accessibilityLabel(Text(.speechRateFast))
                } onEditingChanged: { isEditing in
                    // Plays the sample once the slider is let go, so the new rate can be heard.
                    if !isEditing, let language = model.languageCodes.first {
                        model.preview(language)
                    }
                }
                .accessibilityIdentifier("speechRate")
            } header: {
                Text(.speechRate)
            }

            Section {
                ForEach(model.languageCodes, id: \.self) { code in
                    SpeechVoiceRow(model: model, languageCode: code)
                }
            } header: {
                Text(.speechVoicesHeader)
            } footer: {
                #if targetEnvironment(macCatalyst)
                Text(.speechVoicesFooterMac)
                #else
                Text(.speechVoicesFooter)
                #endif
            }
        }
        .navigationTitle(.speechVoiceSettings)
        .onDisappear { model.stopPreview() }
    }
}
