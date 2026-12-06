import SwiftUI

/// The preview before a backup is restored: what is new, what is already there, what changed,
/// and the user's choices.
struct BackupImportView: View {
    let plan: BackupImportPlan
    @Binding var options: BackupImportOptions
    let onRestore: () -> Void
    let onCancel: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent {
                        Text(plan.manifest.createdAt, format: .dateTime.day().month().year().hour().minute())
                    } label: {
                        Text(.backupCreatedOn)
                    }
                    LabeledContent(.backupRecipeCount, value: plan.items.count, format: .number)
                }

                BackupImportRecipesSection(plan: plan, options: $options)

                if plan.hasShoppingList || plan.hasSettings {
                    Section {
                        if plan.hasShoppingList {
                            Toggle(.backupIncludeShoppingList, isOn: $options.includeShoppingList)
                        }
                        if plan.hasSettings {
                            Toggle(.backupIncludeSettings, isOn: $options.includeSettings)
                        }
                    } header: {
                        Text(.backupMoreData)
                    } footer: {
                        Text(.backupMoreDataFooter)
                    }
                }

                Section {
                } footer: {
                    Text(.backupICloudNote)
                }
            }
            .navigationTitle(.backup)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    // The system's close symbol leaves room for the title.
                    Button(role: .cancel, action: onCancel)
                        .keyboardShortcut(.cancelAction)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(.backupRestoreButton, action: onRestore)
                        .disabled(!plan.hasWork(with: options))
                        .accessibilityIdentifier("confirmRestoreButton")
                }
            }
        }
        .interactiveDismissDisabled()
        .frame(minWidth: 380, idealWidth: 460, minHeight: 520)
    }
}
