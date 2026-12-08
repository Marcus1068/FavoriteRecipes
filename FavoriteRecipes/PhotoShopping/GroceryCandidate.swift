import Foundation

/// A food from the photo that the person can still edit before it goes on the shopping list.
struct GroceryCandidate: Identifiable, Equatable {
    let id: UUID
    var name: String
    /// How many to buy, set by the person; 0 leaves the amount open.
    var count: Int
    /// Only selected candidates go on the shopping list.
    var isSelected = true

    init(id: UUID = UUID(), name: String, count: Int = 0, isSelected: Bool = true) {
        self.id = id
        self.name = name
        self.count = count
        self.isSelected = isSelected
    }

    /// The candidate as an ingredient line, such as "3 tomatoes" or "rice"; `nil` without a name.
    var shoppingLine: String? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return count > 0 ? "\(count) \(trimmed)" : trimmed
    }
}
