import SwiftUI

/// "3 recipes added, 1 updated, 40 already there", plus the shopping list if it changed.
struct BackupSummaryText: View {
    let summary: BackupImportSummary

    var body: some View {
        var lines = [String(localized: .backupRestoredMessage(summary.added, summary.updated, summary.skipped))]
        if summary.shoppingRecipesAdded > 0 {
            lines.append(String(localized: .backupRestoredShoppingList(summary.shoppingRecipesAdded)))
        }
        return Text(verbatim: lines.joined(separator: "\n"))
    }
}
