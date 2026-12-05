import Testing
@testable import FavoriteRecipes

struct StepTimerParserTests {
    private func seconds(_ text: String) -> [Int] {
        StepTimerParser.suggestions(in: text).map(\.seconds)
    }

    @Test func findsMinutesInEnglishAndGerman() {
        #expect(seconds("Simmer for 10 minutes.") == [600])
        #expect(seconds("10 Minuten köcheln lassen") == [600])
        #expect(seconds("Backen, ca. 25 min.") == [1_500])
        #expect(seconds("Nach 1 Minute wenden") == [60])
    }

    @Test func findsHoursAndSeconds() {
        #expect(seconds("2 h im Ofen garen") == [7_200])
        #expect(seconds("Bake for 2 hours") == [7_200])
        #expect(seconds("30 Sekunden anbraten") == [30])
        #expect(seconds("Sear 45 sec per side") == [45])
    }

    @Test func understandsDecimalsAndFractions() {
        #expect(seconds("1,5 Stunden backen") == [5_400])
        #expect(seconds("Bake 1.5 hours") == [5_400])
        #expect(seconds("½ Stunde ruhen") == [1_800])
        #expect(seconds("1½ hours") == [5_400])
    }

    @Test func understandsWrittenOutDurations() {
        #expect(seconds("eine halbe Stunde ziehen lassen") == [1_800])
        #expect(seconds("Rest for half an hour") == [1_800])
        #expect(seconds("anderthalb Stunden schmoren") == [5_400])
        #expect(seconds("eine Viertelstunde kochen") == [900])
        #expect(seconds("Bake for one hour") == [3_600])
    }

    @Test func usesTheShorterTimeOfARange() {
        #expect(seconds("10-15 Minuten garen") == [600])
        #expect(seconds("Cook 8 to 10 minutes") == [480])
    }

    @Test func joinsHoursAndMinutes() {
        let result = StepTimerParser.suggestions(in: "1 Stunde 30 Minuten backen")
        #expect(result.map(\.seconds) == [5_400])
        #expect(result.first?.text == "1 Stunde 30 Minuten")
        #expect(seconds("1 hour and 30 minutes") == [5_400])
        #expect(seconds("2 min 30 sec") == [150])
    }

    @Test func keepsSeparateDurationsApart() {
        #expect(seconds("10 min köcheln, dann 5 min ruhen") == [600, 300])
    }

    @Test func ignoresThingsThatAreNotDurations() {
        #expect(seconds("Bei 200 °C backen").isEmpty)
        #expect(seconds("3 Eier und 5 Honigkekse").isEmpty)
        #expect(seconds("Minuten später servieren").isEmpty)
        #expect(seconds("").isEmpty)
    }

    @Test func ignoresVeryLongWaits() {
        #expect(seconds("48 Stunden marinieren").isEmpty)
        #expect(seconds("12 Stunden ruhen") == [43_200])
    }

    @Test func findsDurationsInSpanishItalianAndFrench() {
        #expect(seconds("Amasa durante 10 minutos") == [600])
        #expect(seconds("Cuoci per 8 minuti") == [480])
        #expect(seconds("Faites cuire 25 minutes") == [1_500])
        #expect(seconds("Hornea 2 horas") == [7_200])
        #expect(seconds("Lascia lievitare 1 ora") == [3_600])
        #expect(seconds("Laissez reposer 2 heures") == [7_200])
        #expect(seconds("Dora 30 segundos") == [30])
        #expect(seconds("Rosola per 45 secondi") == [45])
        #expect(seconds("Saisir 20 secondes") == [20])
    }

    @Test func understandsRangesAndCombinationsInSpanishItalianAndFrench() {
        #expect(seconds("Cocina de 10 a 15 minutos") == [600])
        #expect(seconds("Cuisez 8 à 10 minutes") == [480])
        #expect(seconds("1 hora y 30 minutos") == [5_400])
        #expect(seconds("1 ora e 15 minuti") == [4_500])
        #expect(seconds("1 heure et 20 minutes") == [4_800])
    }

    @Test func understandsWrittenOutDurationsInSpanishItalianAndFrench() {
        #expect(seconds("Deja reposar media hora") == [1_800])
        #expect(seconds("Hornea una hora y media") == [5_400])
        #expect(seconds("un cuarto de hora") == [900])
        #expect(seconds("Lascia riposare mezz'ora") == [1_800])
        #expect(seconds("Cuoci un’ora") == [3_600])
        #expect(seconds("un quarto d'ora") == [900])
        #expect(seconds("Laissez lever une demi-heure") == [1_800])
        #expect(seconds("une heure et demie") == [5_400])
        #expect(seconds("un quart d'heure") == [900])
    }

    @Test func ignoresNonDurationsInSpanishItalianAndFrench() {
        #expect(seconds("Hornea a 250 °C").isEmpty)
        #expect(seconds("Aggiungi 2 uova e 3 cucchiai di olio").isEmpty)
        #expect(seconds("Ora aggiungi il sale").isEmpty)
        #expect(seconds("Ajoutez 2 œufs à la pâte").isEmpty)
    }

    @Test func caseDoesNotMatter() {
        #expect(seconds("10 MINUTEN") == [600])
    }
}
