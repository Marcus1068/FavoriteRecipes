import AppIntents
import SwiftUI
import WidgetKit

/// The items still to buy, each with a checkbox that ticks it right in the widget.
struct ShoppingListWidgetView: View {
    let entry: ShoppingListEntry
    @Environment(\.widgetFamily) private var family

    /// How many items fit; the rest are counted below them.
    private var capacity: Int {
        switch family {
        case .systemLarge: 10
        case .systemMedium: 4
        default: 3
        }
    }

    var body: some View {
        let open = entry.openItems
        VStack(alignment: .leading, spacing: 6) {
            Label {
                Text(.shoppingListWidget)
            } icon: {
                Image(systemName: "cart")
            }
            .font(family == .systemSmall ? .subheadline.bold() : .headline)
            .lineLimit(1)
            .foregroundStyle(.tint)

            if open.isEmpty {
                Spacer(minLength: 0)
                Text(entry.items.isEmpty ? .shoppingListWidgetEmpty : .shoppingListWidgetDone)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
            } else {
                ForEach(open.prefix(capacity)) { item in
                    Button(intent: ToggleShoppingItemIntent(itemID: item.id)) {
                        Label {
                            Text(item.text)
                                .lineLimit(1)
                                .foregroundStyle(.primary)
                        } icon: {
                            Image(systemName: "circle")
                                .foregroundStyle(.secondary)
                        }
                        .font(family == .systemSmall ? .footnote : .subheadline)
                    }
                    .buttonStyle(.plain)
                }
                if open.count > capacity {
                    Text(.shoppingListWidgetMore(open.count - capacity))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(.fill.tertiary, for: .widget)
        .widgetURL(WidgetLink.shoppingList.url)
    }
}
