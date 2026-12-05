import SwiftUI

/// "Added to the shopping list", shown in the tab view's bottom accessory above the tab bar.
/// It hides itself after a few seconds.
struct ShoppingAddedBanner: View {
    let store: ShoppingStore

    var body: some View {
        Label {
            HStack {
                Text(.addedToShoppingList).font(.subheadline.bold())
                if let title = store.lastAddedTitle {
                    Text(title).font(.footnote).foregroundStyle(.secondary)
                }
            }
            .lineLimit(1)
        } icon: {
            Image(systemName: "cart.badge.plus")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("shoppingAddedBanner")
        .task(id: store.addedCount) {
            guard store.lastAddedTitle != nil else { return }
            AccessibilityNotification.Announcement(String(localized: .addedToShoppingList)).post()
            try? await Task.sleep(for: .seconds(3))
            store.dismissAddedNotice()
        }
    }
}
