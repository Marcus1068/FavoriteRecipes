import SwiftUI

/// The recipes that fit, or a hint when nothing was entered or nothing fits.
struct WhatCanICookResults: View {
    let hasIngredients: Bool
    let matches: [PantryMatch]
    let onOpen: (PantryMatch) -> Void
    let onAddMissing: (PantryMatch) -> Void

    var body: some View {
        Section {
            if !hasIngredients {
                Text(.whatCanICookHint)
                    .foregroundStyle(.secondary)
            } else if matches.isEmpty {
                Text(.whatCanICookNoMatches)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(matches) { match in
                    PantryMatchRow(match: match) { onOpen(match) }
                        .swipeActions {
                            if !match.missing.isEmpty {
                                Button(.whatCanICookAddMissing, systemImage: "cart.badge.plus") {
                                    onAddMissing(match)
                                }
                                .tint(.accentColor)
                            }
                        }
                        .contextMenu {
                            if !match.missing.isEmpty {
                                Button(.whatCanICookAddMissing, systemImage: "cart.badge.plus") {
                                    onAddMissing(match)
                                }
                            }
                        }
                }
            }
        } header: {
            Text(.whatCanICookRecipes)
        }
    }
}
