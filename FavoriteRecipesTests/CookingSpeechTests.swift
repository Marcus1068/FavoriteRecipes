import Foundation
import Testing
@testable import FavoriteRecipes

struct SpeechTextTests {
    @Test func findsTheRecipeLanguage() {
        let german = ["Die Zwiebeln fein hacken und in Butter anbraten.", "Mit Salz und Pfeffer abschmecken."]
        let italian = ["Tagliare le cipolle e farle rosolare nel burro.", "Aggiustare di sale e pepe."]
        #expect(SpeechText.language(of: german) == "de")
        #expect(SpeechText.language(of: italian) == "it")
        #expect(SpeechText.language(of: []) == nil)
    }

    @Test func writesOutGermanAbbreviations() {
        let spoken = SpeechText.spoken("2 EL Öl erhitzen, ca. 10 Min. braten, z. B. mit 1 TL Salz.", language: "de")
        #expect(spoken == "2 Esslöffel Öl erhitzen, circa 10 Minuten braten, zum Beispiel mit 1 Teelöffel Salz.")
    }

    @Test func leavesWordsThatOnlyContainAnAbbreviation() {
        #expect(SpeechText.spoken("Paprika. HOTEL", language: "de") == "Paprika. HOTEL")
        // Spanish "el" is a word, not a German tablespoon.
        #expect(SpeechText.spoken("Añadir el aceite", language: "es") == "Añadir el aceite")
    }

    @Test func usesTheAbbreviationsOfTheRecipeLanguage() {
        #expect(SpeechText.spoken("Add 2 tbsp oil", language: "en") == "Add 2 tablespoons oil")
        #expect(SpeechText.spoken("Sale q.b.", language: "it") == "Sale quanto basta")
        #expect(SpeechText.spoken("2 EL Öl", language: nil) == "2 EL Öl")
    }
}

/// Records what would be spoken, and can finish speaking like the real voice.
final class RecordingSpeaker: StepSpeaking {
    var onFinish: (() -> Void)?
    private(set) var spoken: [SpeechRequest] = []
    private(set) var stopCount = 0

    func speak(_ request: SpeechRequest) { spoken.append(request) }
    func stop() { stopCount += 1 }
    func finish() { onFinish?() }
}

/// User defaults of their own, so tests neither see nor change the app's settings.
func isolatedDefaults() -> UserDefaults {
    let name = "test-\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: name) ?? .standard
    defaults.removePersistentDomain(forName: name)
    return defaults
}

let germanVoices = [
    SpeechVoiceOption(id: "de.anna", name: "Anna", language: "de-DE", quality: .standard),
    SpeechVoiceOption(id: "de.markus", name: "Markus", language: "de-DE", quality: .enhanced)
]

struct CookingSpeechTests {
    private let steps = ["Die Nudeln in Salzwasser kochen.", "2 EL Butter in der Pfanne schmelzen."]

    private func makeSpeech(
        _ speaker: RecordingSpeaker,
        preferences: SpeechVoicePreferences = SpeechVoicePreferences(defaults: isolatedDefaults())
    ) -> CookingSpeech {
        CookingSpeech(steps: steps, speaker: speaker, preferences: preferences, installedVoices: { germanVoices })
    }

    @Test func speakerButtonReadsAndStops() {
        let speaker = RecordingSpeaker()
        let speech = makeSpeech(speaker)
        speech.toggle(steps[1])
        #expect(speech.isSpeaking)
        #expect(speaker.spoken.first?.text == "2 Esslöffel Butter in der Pfanne schmelzen.")
        #expect(speaker.spoken.first?.language == "de")

        speech.toggle(steps[1])
        #expect(!speech.isSpeaking)
        #expect(speaker.stopCount == 1)
    }

    @Test func isDoneWhenTheVoiceFinishes() {
        let speaker = RecordingSpeaker()
        let speech = makeSpeech(speaker)
        speech.speak(steps[0])
        speaker.finish()
        #expect(!speech.isSpeaking)
    }

    @Test func changingTheStepStopsReading() {
        let speaker = RecordingSpeaker()
        let speech = makeSpeech(speaker)
        speech.speak(steps[0])
        speech.stepChanged(to: steps[1], readsAutomatically: false)
        #expect(!speech.isSpeaking)
        #expect(speaker.spoken.count == 1)
    }

    @Test func readsEachStepWhenAutomatic() {
        let speaker = RecordingSpeaker()
        let speech = makeSpeech(speaker)
        speech.stepChanged(to: steps[1], readsAutomatically: true)
        #expect(speech.isSpeaking)
        #expect(speaker.spoken.map(\.text) == ["2 Esslöffel Butter in der Pfanne schmelzen."])
    }

    @Test func emptyStepIsNotRead() {
        let speaker = RecordingSpeaker()
        let speech = makeSpeech(speaker)
        speech.speak("   ")
        #expect(!speech.isSpeaking)
        #expect(speaker.spoken.isEmpty)
    }

    @Test func usesTheChosenVoiceAndRate() {
        let speaker = RecordingSpeaker()
        let preferences = SpeechVoicePreferences(defaults: isolatedDefaults())
        preferences.setVoiceIdentifier("de.markus", for: "de")
        preferences.rate = 0.4
        let speech = makeSpeech(speaker, preferences: preferences)
        speech.speak(steps[0])
        #expect(speaker.spoken.first?.voiceIdentifier == "de.markus")
        #expect(speaker.spoken.first?.rate == 0.4)
    }
}

struct SpeechVoicePreferencesTests {
    @Test func startsWithTheSystemVoiceAndNormalRate() {
        let preferences = SpeechVoicePreferences(defaults: isolatedDefaults())
        #expect(preferences.voiceIdentifier(for: "de") == nil)
        #expect(preferences.rate == SpeechVoicePreferences.defaultRate)
    }

    @Test func keepsTheRateInRange() {
        let preferences = SpeechVoicePreferences(defaults: isolatedDefaults())
        preferences.rate = 5
        #expect(preferences.rate == SpeechVoicePreferences.rateRange.upperBound)
        preferences.rate = 0
        #expect(preferences.rate == SpeechVoicePreferences.rateRange.lowerBound)
    }

    @Test func fallsBackWhenTheChosenVoiceIsGone() {
        let preferences = SpeechVoicePreferences(defaults: isolatedDefaults())
        preferences.setVoiceIdentifier("de.markus", for: "de")
        #expect(preferences.voiceIdentifier(forRecipeLanguage: "de", installed: germanVoices) == "de.markus")
        #expect(preferences.voiceIdentifier(forRecipeLanguage: "de", installed: [germanVoices[0]]) == nil)
        #expect(preferences.voiceIdentifier(forRecipeLanguage: "it", installed: germanVoices) == nil)
        #expect(preferences.voiceIdentifier(forRecipeLanguage: nil, installed: germanVoices) == nil)
    }

    @Test func voicesOfALanguageBestFirst() {
        let voices = germanVoices + [
            SpeechVoiceOption(id: "de.helena", name: "Helena", language: "de-AT", quality: .premium),
            SpeechVoiceOption(id: "it.alice", name: "Alice", language: "it-IT", quality: .premium)
        ]
        let ids = SpeechVoiceOption.choices(for: "de", from: voices).map(\.id)
        #expect(ids == ["de.helena", "de.markus", "de.anna"])
    }
}

struct SpeechVoiceSettingsModelTests {
    private let voices = germanVoices + [
        SpeechVoiceOption(id: "en.ava", name: "Ava", language: "en-US", quality: .premium)
    ]

    @Test func offersLanguagesWithVoicesAppLanguageFirst() {
        let model = SpeechVoiceSettingsModel(
            voices: voices, preferences: SpeechVoicePreferences(defaults: isolatedDefaults()),
            speaker: RecordingSpeaker(), appLanguage: "en"
        )
        #expect(model.languageCodes == ["en", "de"])
    }

    @Test func choosingAVoiceSavesItAndPlaysTheSample() {
        let speaker = RecordingSpeaker()
        let preferences = SpeechVoicePreferences(defaults: isolatedDefaults())
        let model = SpeechVoiceSettingsModel(
            voices: voices, preferences: preferences, speaker: speaker, appLanguage: "de"
        )
        model.setVoice("de.markus", for: "de")
        #expect(model.voice(for: "de") == "de.markus")
        #expect(preferences.voiceIdentifier(for: "de") == "de.markus")
        #expect(speaker.spoken.last?.voiceIdentifier == "de.markus")
        #expect(speaker.spoken.last?.text == SpeechSample.sentence(for: "de"))
        #expect(model.previewingLanguage == "de")

        speaker.onFinish?()
        #expect(model.previewingLanguage == nil)
    }

    @Test func previewButtonStopsTheSample() {
        let speaker = RecordingSpeaker()
        let model = SpeechVoiceSettingsModel(
            voices: voices, preferences: SpeechVoicePreferences(defaults: isolatedDefaults()),
            speaker: speaker, appLanguage: "de"
        )
        model.togglePreview("en")
        #expect(model.previewingLanguage == "en")
        model.togglePreview("en")
        #expect(model.previewingLanguage == nil)
        #expect(speaker.stopCount == 1)
    }

    @Test func rateIsSavedInRange() {
        let preferences = SpeechVoicePreferences(defaults: isolatedDefaults())
        let model = SpeechVoiceSettingsModel(
            voices: voices, preferences: preferences, speaker: RecordingSpeaker()
        )
        model.rate = 0.9
        #expect(model.rate == SpeechVoicePreferences.rateRange.upperBound)
        #expect(preferences.rate == model.rate)
    }
}
