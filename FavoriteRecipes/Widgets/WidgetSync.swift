import SwiftData
import SwiftUI

extension View {
    /// Keeps the widgets up to date and takes over the items ticked in the shopping list widget.
    func widgetSync() -> some View {
        modifier(WidgetSync())
    }
}

private struct WidgetSync: ViewModifier {
    @Environment(ShoppingStore.self) private var shoppingStore
    @Environment(\.scenePhase) private var scenePhase
    @Query private var recipes: [Recipe]
    @AppStorage("shoppingGroupsByAisle") private var groupsByAisle = true

    /// UI tests leave the widgets alone; the screenshots for the App Store fill them with their data.
    private var isEnabled: Bool {
        !UITestSupport.isActive || ShowcaseData.isActive
    }

    func body(content: Content) -> some View {
        content
            .task(id: SpotlightIndexer.signature(of: recipes)) {
                guard isEnabled else { return }
                // Waits briefly, so typing in the editor doesn't rewrite the widgets on every key.
                do {
                    try await Task.sleep(for: .seconds(2))
                } catch {
                    return
                }
                await WidgetSnapshotWriter.writeRecipes(recipes)
            }
            .onChange(of: shoppingItems, initial: true) { _, items in
                guard isEnabled else { return }
                WidgetSnapshotWriter.writeShopping(items)
            }
            .onChange(of: scenePhase, initial: true) { _, phase in
                guard isEnabled, phase == .active else { return }
                shoppingStore.applyTicks(WidgetShoppingTicks().take())
            }
    }

    private var shoppingItems: [WidgetShoppingItem] {
        WidgetSnapshotWriter.shoppingItems(of: shoppingStore, groupedByAisle: groupsByAisle)
    }
}
