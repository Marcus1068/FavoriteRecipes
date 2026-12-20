import SwiftUI

/// The toolbar button on the Recipes page that opens "What Can I Cook?".
struct WhatCanICookButton: View {
    /// Opens the chosen recipe after the sheet has closed.
    let onOpen: (UUID) -> Void

    @State private var isPresented = false
    @State private var chosenID: UUID?

    var body: some View {
        Button(.whatCanICookTitle, systemImage: "refrigerator") {
            isPresented = true
        }
        .help(Text(.whatCanICookTitle))
        .accessibilityIdentifier("whatCanICookButton")
        .sheet(isPresented: $isPresented, onDismiss: openChosen) {
            WhatCanICookView { chosenID = $0 }
        }
    }

    private func openChosen() {
        guard let chosenID else { return }
        self.chosenID = nil
        onOpen(chosenID)
    }
}
