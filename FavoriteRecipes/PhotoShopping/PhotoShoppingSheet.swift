import SwiftUI

/// Shows the foods recognized in a photo, so the person can check and edit them
/// before they go on the shopping list.
struct PhotoShoppingSheet: View {
    let imageData: Data

    @Environment(ShoppingStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var model: PhotoShoppingModel

    init(imageData: Data, recognizer: any GroceryRecognizing) {
        self.imageData = imageData
        _model = State(initialValue: PhotoShoppingModel(recognizer: recognizer))
    }

    var body: some View {
        NavigationStack {
            Group {
                switch model.phase {
                case .recognizing:
                    PhotoShoppingProgress(imageData: imageData)
                case .review:
                    GroceryCandidatesList(model: model)
                case .nothingFound:
                    ContentUnavailableView {
                        Label(.photoShoppingNothingTitle, systemImage: "fork.knife")
                    } description: {
                        Text(.photoShoppingNothingMessage)
                    } actions: {
                        Button(.photoShoppingAddItem, systemImage: "plus", action: model.addCandidate)
                    }
                case .failed:
                    ContentUnavailableView {
                        Label(.photoShoppingFailedTitle, systemImage: "exclamationmark.triangle")
                    } description: {
                        Text(.photoShoppingFailedMessage)
                    }
                }
            }
            .navigationTitle(.photoShoppingTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) { dismiss() }
                        .keyboardShortcut(.cancelAction)
                }
                if model.phase == .review {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(role: .confirm, action: addToList) {
                            Label(.photoShoppingConfirm, systemImage: "cart.badge.plus")
                        }
                        .disabled(!model.canAdd)
                        .accessibilityIdentifier("photoShopping.add")
                    }
                }
            }
        }
        .task { await model.recognize(imageData: imageData) }
    }

    private func addToList() {
        if let recipe = model.shoppingRecipe() {
            store.add(recipe)
        }
        dismiss()
    }
}
