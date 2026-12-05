import SwiftUI

/// Shows what the backup is doing and how far it got.
struct BackupProgressRow: View {
    let title: LocalizedStringResource
    let progress: Double

    var body: some View {
        ProgressView(value: progress) {
            Text(title)
        }
        .accessibilityIdentifier("backupProgress")
    }
}
