import SwiftUI
import SwiftData

/// The whole recipe to read: photo, facts, ingredients, steps and notes, with buttons to cook
/// or edit. Opened by tapping a recipe card; changes are made in `RecipeDetailView`.
struct RecipeReadingView: View {
    @Bindable var recipe: Recipe

    @Environment(\.dismiss) private var dismiss
    @State private var isEditing = false
    @State private var recipeToCook: Recipe?

    var body: some View {
        let content = RecipeReadingContent(recipe: recipe)

        NavigationStack {
            List {
                RecipeReadingHeader(recipe: recipe)

                if content.hasFacts {
                    RecipeReadingFacts(recipe: recipe)
                }

                if content.isEmpty {
                    Section {
                        ContentUnavailableView {
                            Label(.recipeEmptyTitle, systemImage: "text.page")
                        } description: {
                            Text(.recipeEmptyMessage)
                        } actions: {
                            Button(.editRecipe, systemImage: "pencil") { isEditing = true }
                        }
                    }
                }

                if content.hasIngredients {
                    RecipeReadingIngredients(recipe: recipe, content: content)
                }

                if !content.steps.isEmpty {
                    RecipeReadingSteps(steps: content.steps)
                }

                if let notes = content.notes {
                    Section {
                        Text(notes)
                    } header: {
                        Label(.notes, systemImage: "note.text")
                    }
                }

                if let url = recipe.sourceURL {
                    Section {
                        Link(destination: url) {
                            Label(url.host() ?? url.absoluteString, systemImage: "safari")
                        }
                    } header: {
                        Label(.source, systemImage: "link")
                    }
                }

                if let lastCooked = recipe.lastCookedAt {
                    Section {
                        LabeledContent(.cookedTimes) {
                            Text(recipe.cookedCount, format: .number)
                        }
                        LabeledContent(.lastCooked) {
                            Text(lastCooked, format: .dateTime.day().month().year())
                        }
                    } header: {
                        Label(.cookingHistory, systemImage: "frying.pan")
                    }
                }
            }
            .navigationTitle(recipe.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("reading.close")
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(.editRecipe, systemImage: "pencil") { isEditing = true }
                        .accessibilityIdentifier("reading.edit")
                }
                ToolbarItem(placement: .primaryAction) {
                    RecipeReadingMenu(recipe: recipe)
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button(.cookingMode, systemImage: "frying.pan") { recipeToCook = recipe }
                    .buttonStyle(.glassProminent)
                    .controlSize(.large)
                    .padding(.bottom)
                    .accessibilityIdentifier("reading.cook")
            }
        }
        // Room for a whole recipe on iPad and the Mac; on iPhone it stays a full-height sheet.
        .presentationSizing(.page)
        .sheet(isPresented: $isEditing, onDismiss: closeIfDeleted) {
            RecipeDetailView(recipe: recipe)
        }
        .cookingModeCover(item: $recipeToCook)
        .task {
            if ShowcaseData.screen == .cooking { recipeToCook = recipe }
        }
        .tracksPresentation()
    }

    /// The editor can delete the recipe; then there is nothing left to read.
    private func closeIfDeleted() {
        if recipe.isDeleted || recipe.modelContext == nil {
            dismiss()
        }
    }
}
