import SwiftUI

/// A shopping item in the list: ticks on tap, and an item typed in by hand can be swiped away.
struct ShoppingItemEntry: View {
    @Environment(ShoppingStore.self) private var store
    let item: ShoppingItem

    var body: some View {
        let isOwnItem = store.isManualOnly(item)
        ShoppingItemRow(item: item, isChecked: store.isChecked(item), isOwnItem: isOwnItem) {
            store.toggle(item)
        }
        .swipeActions {
            // Only items typed in by hand can go on their own; the others belong to a recipe.
            if isOwnItem {
                Button(.shoppingRemoveItem, systemImage: "trash", role: .destructive) {
                    store.removeManualItem(item)
                }
            }
        }
    }
}
