import Testing
@testable import FavoriteRecipes

/// Cooking mode picks an animation from what a step says, in all five languages.
struct CookingActionClassifierTests {
    nonisolated struct Example: Sendable, CustomTestStringConvertible {
        let step: String
        let expected: CookingAction?

        init(_ step: String, _ expected: CookingAction?) {
            self.step = step
            self.expected = expected
        }

        var testDescription: String { "\(step) → \(expected.map { "\($0)" } ?? "nil")" }
    }

    @Test(arguments: [
        Example("Die Zwiebeln fein würfeln.", .chop),
        Example("Petersilie hacken.", .chop),
        Example("Die Kartoffeln schälen.", .chop),
        Example("Den Backofen auf 180 °C vorheizen.", .oven),
        Example("Nudeln in Salzwasser 8 Minuten kochen.", .boil),
        Example("Das Fleisch scharf anbraten.", .fry),
        Example("Alles gut verrühren.", .stir),
        Example("Die Sahne steif schlagen.", .whisk),
        Example("Den Teig 10 Minuten kneten.", .knead),
        Example("Die Suppe fein pürieren.", .blend),
        Example("Die Würstchen grillen.", .grill),
        Example("Die Nudeln abgießen.", .drain),
        Example("Mit Salz und Pfeffer abschmecken.", .season),
        Example("Über Nacht im Kühlschrank kalt stellen.", .chill),
        Example("Den Teig 1 Stunde gehen lassen.", .rest),
        Example("Mit Basilikum garniert servieren.", .serve)
    ])
    func german(example: Example) {
        #expect(CookingActionClassifier.action(in: example.step) == example.expected)
    }

    @Test(arguments: [
        Example("Finely chop the onions.", .chop),
        Example("Peel the apples.", .chop),
        Example("Preheat the oven to 350 °F.", .oven),
        Example("Bring the water to a boil.", .boil),
        Example("Fry the bacon until crisp.", .fry),
        Example("Stir in the cream.", .stir),
        Example("Whisk the eggs with the sugar.", .whisk),
        Example("Knead the dough until smooth.", .knead),
        Example("Blend until smooth.", .blend),
        Example("Grill the corn for 10 minutes.", .grill),
        Example("Drain the pasta.", .drain),
        Example("Season with salt and pepper.", .season),
        Example("Refrigerate for 2 hours.", .chill),
        Example("Let rest for 10 minutes.", .rest),
        Example("Serve warm.", .serve)
    ])
    func english(example: Example) {
        #expect(CookingActionClassifier.action(in: example.step) == example.expected)
    }

    @Test(arguments: [
        Example("Picar la cebolla finamente.", .chop),
        Example("Precalentar el horno a 200 grados.", .oven),
        Example("Hervir la pasta 10 minutos.", .boil),
        Example("Freír las patatas.", .fry),
        Example("Mezclar bien todos los ingredientes.", .stir),
        Example("Amasar durante 5 minutos.", .knead),
        Example("Escurrir la pasta.", .drain),
        Example("Tritare la cipolla.", .chop),
        Example("Infornare a 180 gradi per 30 minuti.", .oven),
        Example("Far bollire l'acqua.", .boil),
        Example("Soffriggere l'aglio nell'olio.", .fry),
        Example("Mescolare con cura.", .stir),
        Example("Scolare la pasta al dente.", .drain),
        Example("Émincer les oignons.", .chop),
        Example("Enfourner à 200 °C pendant 25 minutes.", .oven),
        Example("Porter à ébullition.", .boil),
        Example("Faire revenir les lardons.", .fry),
        Example("Mélanger délicatement.", .stir),
        Example("Pétrir la pâte.", .knead),
        Example("Laisser reposer 30 minutes.", .rest)
    ])
    func spanishItalianFrench(example: Example) {
        #expect(CookingActionClassifier.action(in: example.step) == example.expected)
    }

    @Test func theOvenWinsWhenItIsMentioned() {
        #expect(CookingActionClassifier.action(in: "Zwiebeln schneiden und alles im Ofen backen.") == .oven)
        #expect(CookingActionClassifier.action(in: "Chop the herbs while the oven preheats.") == .oven)
    }

    @Test func otherwiseTheFirstActionWins() {
        #expect(CookingActionClassifier.action(in: "Nudeln kochen, dann abgießen.") == .boil)
        #expect(CookingActionClassifier.action(in: "Abgießen und mit Pesto vermischen.") == .drain)
    }

    @Test func aTemperatureAloneMeansTheOven() {
        #expect(CookingActionClassifier.action(in: "Cuoci a 250 °C per 8 minuti.") == .oven)
        #expect(CookingActionClassifier.action(in: "Faites cuire à 250 °C pendant 8 minutes.") == .oven)
        #expect(CookingActionClassifier.action(in: "Frire à 180 °C.") == .fry)
    }

    @Test func similarWordsAreNotActions() {
        #expect(CookingActionClassifier.action(in: "Tagliatelle mit Lachs") == nil)
        #expect(CookingActionClassifier.action(in: "Add four eggs.") == nil)
        #expect(CookingActionClassifier.action(in: "Den Rest der Sahne dazugeben.") == nil)
        #expect(CookingActionClassifier.action(in: "Das Hackfleisch dazugeben.") == nil)
        #expect(CookingActionClassifier.action(in: "") == nil)
    }

    @Test func readsOvenTemperatures() {
        #expect(CookingActionClassifier.ovenTemperature(in: "Backofen auf 180 °C vorheizen") == "180 °C")
        #expect(CookingActionClassifier.ovenTemperature(in: "Preheat to 350°F") == "350 °F")
        #expect(CookingActionClassifier.ovenTemperature(in: "Bei 200 Grad backen") == "200 °C")
        #expect(CookingActionClassifier.ovenTemperature(in: "Infornare a 180 gradi") == "180 °C")
        #expect(CookingActionClassifier.ovenTemperature(in: "Bake at 400 degrees") == "400°")
        #expect(CookingActionClassifier.ovenTemperature(in: "Im Ofen goldbraun backen") == nil)
    }
}
