import SwiftUI
import SwiftData

/// "Recipe deleted — Undo", shown in the tab view's bottom accessory above the tab bar,
/// where it covers no toolbar buttons. It hides itself after a few seconds.
struct UndoDeleteBanner: View {
    let model: UndoDeleteModel

    @Environment(\.modelContext) private var modelContext

    private let visibleTime = Duration.seconds(7)

    var body: some View {
        HStack {
            Label(message, systemImage: "trash")
                .font(.subheadline)
                .lineLimit(1)
            Spacer()
            Button(.undo) {
                model.undo(in: modelContext)
            }
            .bold()
            .accessibilityIdentifier("undoButton")
        }
        .padding(.horizontal)
        .task(id: model.deletionID) {
            guard model.canUndo else { return }
            AccessibilityNotification.Announcement(String(localized: message)).post()
            try? await Task.sleep(for: visibleTime)
            model.dismiss()
        }
    }

    private var message: LocalizedStringResource {
        model.deleted.count == 1 ? .recipeDeleted : .recipesDeleted(model.deleted.count)
    }
}
