import SwiftUI

/// The recognized foods, editable, with a row to add one the photo missed.
struct GroceryCandidatesList: View {
    @Bindable var model: PhotoShoppingModel

    var body: some View {
        List {
            Section {
                ForEach($model.candidates) { $candidate in
                    GroceryCandidateRow(candidate: $candidate)
                }
                .onDelete(perform: model.removeCandidates)
                Button(.photoShoppingAddItem, systemImage: "plus", action: model.addCandidate)
                    .accessibilityIdentifier("photoShopping.addItem")
            } footer: {
                Text(.photoShoppingFooter)
            }
        }
    }
}
