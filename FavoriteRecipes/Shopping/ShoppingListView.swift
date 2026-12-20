import SwiftUI

/// The shopping tab: ticked items, the recipes behind them, and ways to take the list to the shop.
struct ShoppingListView: View {
    @Environment(ShoppingStore.self) private var store
    @State private var showClearConfirmation = false
    @State private var remindersOutcome: RemindersOutcome?
    @State private var photoShopping = PhotoShoppingFlow()
    /// "Add Item" on the empty list shows the list with its input row.
    @State private var isAddingFirstItem = false
    @Environment(\.openURL) private var openURL
    /// Groups the items by supermarket aisle instead of listing them in the order they were added.
    @AppStorage("shoppingGroupsByAisle") private var groupsByAisle = true

    /// Replaceable so tests can run without the Reminders app.
    var reminders: any RemindersExporting = RemindersExporter()

    var body: some View {
        NavigationStack {
            Group {
                if store.isEmpty && !isAddingFirstItem {
                    ContentUnavailableView {
                        Label(.shoppingListEmptyTitle, systemImage: "cart")
                    } description: {
                        if offersPhotoShopping {
                            Text(.shoppingListEmptyMessagePhoto)
                        } else {
                            Text(.shoppingListEmptyMessage)
                        }
                    } actions: {
                        Button(.shoppingAddItem, systemImage: "plus") { isAddingFirstItem = true }
                            .buttonStyle(.borderedProminent)
                            .accessibilityIdentifier("shopping.addItem")
                        if offersPhotoShopping {
                            PhotoShoppingMenu(flow: photoShopping)
                                .buttonStyle(.bordered)
                        }
                    }
                } else {
                    List {
                        Section {
                            ShoppingAddItemField(onAdd: store.addManualItem, focusesOnAppear: isAddingFirstItem)
                            if !groupsByAisle {
                                ForEach(store.items) { item in
                                    ShoppingItemEntry(item: item)
                                }
                            }
                        } header: {
                            Text(.shoppingItems)
                        }

                        if groupsByAisle {
                            ForEach(ShoppingAisleSection.sections(for: store.items)) { section in
                                Section {
                                    ForEach(section.items) { item in
                                        ShoppingItemEntry(item: item)
                                    }
                                } header: {
                                    ShoppingAisleHeader(aisle: section.aisle)
                                }
                            }
                        }

                        if !store.recipes.isEmpty {
                            Section {
                                ForEach(store.recipes) { recipe in
                                    ShoppingRecipeRow(recipe: recipe)
                                        .swipeActions {
                                            Button(
                                                recipe.isManual ? LocalizedStringResource.shoppingRemoveOwnItems
                                                    : .shoppingRemoveRecipe,
                                                systemImage: "trash", role: .destructive
                                            ) {
                                                store.remove(recipe)
                                            }
                                        }
                                }
                            } header: {
                                Text(.shoppingRecipes)
                            }
                        }
                    }
                }
            }
            .navigationTitle(.shoppingListTitle)
            .toolbar {
                if offersPhotoShopping {
                    ToolbarItem(placement: .primaryAction) {
                        PhotoShoppingMenu(flow: photoShopping)
                    }
                }
                if !store.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        Menu {
                            ShareLink(item: store.shareText) {
                                Label(.shoppingShare, systemImage: "square.and.arrow.up")
                            }
                            Button(.shoppingSendToReminders, systemImage: "checklist", action: sendToReminders)
                                .accessibilityIdentifier("shopping.reminders")
                            Divider()
                            Toggle(isOn: $groupsByAisle) {
                                Label(.shoppingGroupByAisle, systemImage: "square.grid.3x2")
                            }
                            .accessibilityIdentifier("shopping.groupByAisle")
                            Divider()
                            Button(.shoppingClearChecked, systemImage: "checkmark.circle", action: store.clearChecked)
                                .accessibilityIdentifier("shopping.clearChecked")
                            Button(.shoppingClearAll, systemImage: "trash", role: .destructive) {
                                showClearConfirmation = true
                            }
                            .accessibilityIdentifier("shopping.clearAll")
                        } label: {
                            Label(.shoppingListTitle, systemImage: "ellipsis.circle")
                        }
                        .accessibilityIdentifier("shopping.menu")
                        .help(Text(.moreActions))
                        // Attached to the menu button, so on iPad the popover points at it.
                        .confirmationDialog(
                            .shoppingClearAllConfirm, isPresented: $showClearConfirmation, titleVisibility: .visible
                        ) {
                            Button(.shoppingClearAll, role: .destructive, action: store.clearAll)
                                .accessibilityIdentifier("shopping.confirmClearAll")
                        }
                    }
                }
            }
            .photoShopping(photoShopping, recognizer: PhotoShopping.makeRecognizer())
            .onDisappear { isAddingFirstItem = false }
            .alert(
                Text(remindersOutcome?.message ?? .remindersAdded),
                isPresented: Binding(get: { remindersOutcome != nil }, set: { if !$0 { remindersOutcome = nil } }),
                presenting: remindersOutcome
            ) { outcome in
                if outcome.offersSettings {
                    Button(.remindersOpenSettings, action: openAppSettings)
                        .accessibilityIdentifier("shopping.openSettings")
                    Button(.cancel, role: .cancel) {}
                } else {
                    Button(.ok) {}
                }
            }
        }
    }

    /// True where foods can be recognized in a photo (iOS 27 with Apple Intelligence).
    private var offersPhotoShopping: Bool {
        PhotoShopping.makeRecognizer() != nil
    }

    private func sendToReminders() {
        let items = store.openItemTexts
        Task {
            remindersOutcome = await RemindersOutcome.send(
                items, listName: String(localized: .shoppingListTitle), with: reminders
            )
        }
    }

    /// Opens the app's page in Settings, where the Reminders access can be turned back on.
    /// SwiftUI has no API for this on iOS, so it uses UIKit's settings URL.
    private func openAppSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        openURL(url)
    }
}
