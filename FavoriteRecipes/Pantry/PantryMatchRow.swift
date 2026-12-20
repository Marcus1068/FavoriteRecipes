import SwiftUI

/// A recipe that fits what is at home, with what is still missing.
struct PantryMatchRow: View {
    let match: PantryMatch
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 2) {
                Text(match.recipe.title)
                    .foregroundStyle(.primary)
                if match.missing.isEmpty {
                    Label {
                        Text(.whatCanICookEverything)
                    } icon: {
                        Image(systemName: "checkmark.circle.fill")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.green)
                } else {
                    Text(.whatCanICookMissing(match.missingNames.formatted(.list(type: .and))))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("whatCanICook.match")
    }
}
