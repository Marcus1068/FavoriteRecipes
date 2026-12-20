import SwiftUI

/// The heading of an aisle on the shopping list, with its symbol.
struct ShoppingAisleHeader: View {
    let aisle: ShoppingAisle

    var body: some View {
        Label {
            Text(aisle.title)
        } icon: {
            Image(systemName: aisle.systemImage)
                .accessibilityHidden(true)
        }
    }
}
