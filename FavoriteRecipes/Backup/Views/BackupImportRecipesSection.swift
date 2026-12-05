import SwiftUI

/// How many recipes of the backup are new, already there or changed, and what to do with changed ones.
struct BackupImportRecipesSection: View {
    let plan: BackupImportPlan
    @Binding var options: BackupImportOptions

    var body: some View {
        let changed = plan.count(.changed)
        let similar = plan.count(.similarName)
        Section {
            LabeledContent(.backupNew, value: plan.count(.new, .similarName), format: .number)
            LabeledContent(.backupAlreadyThere, value: plan.count(.identical, .sameContent), format: .number)
            if changed > 0 {
                BackupRecipeNames(title: .backupChanged, names: plan.names(.changed))
                Picker(.backupChangedPolicy, selection: $options.changes) {
                    ForEach(BackupChangePolicy.allCases) { policy in
                        Text(policy.title).tag(policy)
                    }
                }
            }
            if similar > 0 {
                BackupRecipeNames(title: .backupSimilarRecipes, names: plan.names(.similarName))
            }
        } header: {
            Text(.backupRecipes)
        } footer: {
            if plan.count(.new, .similarName, .changed) == 0 {
                Text(.backupNothingNew)
            } else {
                Text(similar > 0 ? .backupRecipesFooterSimilar : .backupRecipesFooter)
            }
        }
    }
}
