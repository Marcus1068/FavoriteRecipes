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
private final class RecordingSpeaker: StepSpeaking {
    var onFinish: (() -> Void)?
    private(set) var spoken: [(text: String, language: String?)] = []
    private(set) var stopCount = 0

    func speak(_ text: String, language: String?) { spoken.append((text, language)) }
    func stop() { stopCount += 1 }
    func finish() { onFinish?() }
}

struct CookingSpeechTests {
    private let steps = ["Die Nudeln in Salzwasser kochen.", "2 EL Butter in der Pfanne schmelzen."]

    @Test func speakerButtonReadsAndStops() {
        let speaker = RecordingSpeaker()
        let speech = CookingSpeech(steps: steps, speaker: speaker)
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
        let speech = CookingSpeech(steps: steps, speaker: speaker)
        speech.speak(steps[0])
        speaker.finish()
        #expect(!speech.isSpeaking)
    }

    @Test func changingTheStepStopsReading() {
        let speaker = RecordingSpeaker()
        let speech = CookingSpeech(steps: steps, speaker: speaker)
        speech.speak(steps[0])
        speech.stepChanged(to: steps[1], readsAutomatically: false)
        #expect(!speech.isSpeaking)
        #expect(speaker.spoken.count == 1)
    }

    @Test func readsEachStepWhenAutomatic() {
        let speaker = RecordingSpeaker()
        let speech = CookingSpeech(steps: steps, speaker: speaker)
        speech.stepChanged(to: steps[1], readsAutomatically: true)
        #expect(speech.isSpeaking)
        #expect(speaker.spoken.map(\.text) == ["2 Esslöffel Butter in der Pfanne schmelzen."])
    }

    @Test func emptyStepIsNotRead() {
        let speaker = RecordingSpeaker()
        let speech = CookingSpeech(steps: steps, speaker: speaker)
        speech.speak("   ")
        #expect(!speech.isSpeaking)
        #expect(speaker.spoken.isEmpty)
    }
}
