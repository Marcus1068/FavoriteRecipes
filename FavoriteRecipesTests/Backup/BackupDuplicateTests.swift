import Foundation
import SwiftData
import Testing
@testable import FavoriteRecipes

/// How restoring a backup recognises recipes that are already in the app.
@MainActor
struct BackupDuplicateTests: BackupTesting {
    @Test func aRecipeChangedSinceTheBackupIsLeftAloneByDefault() async throws {
        let container = try makeContainer()
        let pizza = try insertPizza(into: container)
        let url = try await backup(of: container)
        pizza.notes = "Neu: mit Burrata"
        try container.mainContext.save()

        let (plan, _) = try await plan(url, into: container)
        #expect(plan.count(.changed) == 1)
        #expect(plan.names(.changed) == ["Pizza Margherita"])
        #expect(!plan.hasWork(with: BackupImportOptions(includeShoppingList: false)))

        let summary = try await restore(url, into: container)
        #expect(summary.skipped == 1)
        #expect(try recipes(in: container).map(\.notes) == ["Neu: mit Burrata"])
    }

    @Test func aChangedPhotoCountsAsAChange() async throws {
        let container = try makeContainer()
        let pizza = try insertPizza(into: container)
        let url = try await backup(of: container)
        pizza.recipeImageData = otherPhoto
        try container.mainContext.save()

        let (plan, _) = try await plan(url, into: container)
        #expect(plan.count(.changed) == 1)
    }

    @Test func theBackupVersionCanReplaceAChangedRecipe() async throws {
        let container = try makeContainer()
        let pizza = try insertPizza(into: container)
        let url = try await backup(of: container)
        pizza.name = "Pizza Bianca"
        pizza.recipeImageData = otherPhoto
        try container.mainContext.save()

        let summary = try await restore(url, into: container, options: BackupImportOptions(changes: .useBackup))
        #expect(summary.updated == 1)
        let all = try recipes(in: container)
        #expect(all.map(\.name) == ["Pizza Margherita"])
        #expect(all.first?.recipeImageData == photo)
    }

    @Test func bothVersionsCanBeKept() async throws {
        let container = try makeContainer()
        let pizza = try insertPizza(into: container)
        let url = try await backup(of: container)
        pizza.name = "Pizza Bianca"
        try container.mainContext.save()

        let summary = try await restore(url, into: container, options: BackupImportOptions(changes: .keepBoth))
        #expect(summary.added == 1)
        let all = try recipes(in: container)
        #expect(all.map(\.name) == ["Pizza Bianca", "Pizza Margherita"])
        #expect(Set(all.map(\.id)).count == 2)

        // The kept copy is recognised the next time.
        let (again, _) = try await plan(url, into: container)
        #expect(again.count(.changed) == 1)
        #expect(again.count(.new, .similarName) == 0)
    }

    @Test func theSameRecipeUnderAnotherIDIsSkipped() async throws {
        let source = try makeContainer()
        try insertPizza(into: source)
        let url = try await backup(of: source)

        // The same recipe, e.g. received as a shared file: other id, other spacing and case.
        let target = try makeContainer()
        let copy = try insertPizza(into: target)
        copy.name = "  pizza  MARGHERITA "
        copy.isFavorite = false
        try target.mainContext.save()

        let (plan, _) = try await plan(url, into: target)
        #expect(plan.count(.sameContent) == 1)
        #expect(try await restore(url, into: target).added == 0)
    }

    @Test func aRecipeWithOnlyTheSameNameIsAddedAndListed() async throws {
        let source = try makeContainer()
        try insertPizza(into: source)
        let url = try await backup(of: source)

        let target = try makeContainer()
        let other = Recipe(name: "Pizza Margherita", category: .vegetarian)
        other.ingredientsText = "Fertigteig"
        target.mainContext.insert(other)
        try target.mainContext.save()

        let (plan, _) = try await plan(url, into: target)
        #expect(plan.count(.similarName) == 1)
        #expect(plan.names(.similarName) == ["Pizza Margherita"])
        #expect(try await restore(url, into: target).added == 1)
        #expect(try recipes(in: target).count == 2)
    }

    @Test func sameTextWithAnotherPhotoIsNotTheSameRecipe() async throws {
        let source = try makeContainer()
        try insertPizza(into: source)
        let url = try await backup(of: source)

        let target = try makeContainer()
        let copy = try insertPizza(into: target)
        copy.recipeImageData = otherPhoto
        try target.mainContext.save()

        let (plan, _) = try await plan(url, into: target)
        #expect(plan.count(.similarName) == 1)
    }
}
