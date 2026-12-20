import Foundation
import Testing
@testable import FavoriteRecipes

struct WhatCanICookModelTests {

    private func makeDefaults() -> UserDefaults {
        let name = "WhatCanICookModelTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name) ?? .standard
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    @Test func commasSeparateIngredientsAndDuplicatesAreSkipped() {
        let model = WhatCanICookModel(defaults: makeDefaults(), key: "pantry")
        model.add("Tomaten, Eier")
        model.add("eier")
        model.add(" ")
        #expect(model.ingredients == ["Tomaten", "Eier"])
    }

    @Test func theListIsKeptForTheNextVisit() {
        let defaults = makeDefaults()
        WhatCanICookModel(defaults: defaults, key: "pantry").add("Milch")
        #expect(WhatCanICookModel(defaults: defaults, key: "pantry").ingredients == ["Milch"])
    }

    @Test func removing() {
        let model = WhatCanICookModel(defaults: makeDefaults(), key: "pantry")
        model.add("Milch, Mehl, Zucker")
        model.remove(atOffsets: [1])
        #expect(model.ingredients == ["Milch", "Zucker"])
        model.removeAll()
        #expect(model.ingredients.isEmpty)
    }
}
