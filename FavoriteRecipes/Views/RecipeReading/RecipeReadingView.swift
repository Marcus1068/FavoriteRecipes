import SwiftUI
import SwiftData

/// The whole recipe to read: photo, facts, ingredients, steps and notes, with buttons to cook
/// or edit. Opened by tapping a recipe card; changes are made in `RecipeDetailView`.
struct RecipeReadingView: View {
    @Bindable var recipe: Recipe
    /// The row the reader scrolled to. Kept by the presenting view, because the system rebuilds
    /// this view when the iPhone Duo is unfolded, and the list would start at the top again.
    @Binding var scrollAnchor: ReadingAnchor?
    /// Shown in a Mac window of its own rather than as a sheet; the window has its own close button.
    var isInWindow = false

    @Environment(\.dismiss) private var dismiss
    private let appModels = AppModels()
    @State private var isEditing = false
    @State private var recipeToCook: Recipe?
    @State private var scrollTracker = ReadingScrollTracker()

    var body: some View {
        let content = RecipeReadingContent(recipe: recipe)

        NavigationStack {
            // `List` ignores `ScrollPosition`, so the reader's proxy scrolls back to the anchor.
            ScrollViewReader { proxy in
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
                                .readingAnchor(.notes)
                        } header: {
                            Label(.notes, systemImage: "note.text")
                        }
                    }

                    if let url = recipe.sourceURL {
                        Section {
                            Link(destination: url) {
                                Label(url.host() ?? url.absoluteString, systemImage: "safari")
                            }
                            .readingAnchor(.source)
                        } header: {
                            Label(.source, systemImage: "link")
                        }
                    }

                    if let lastCooked = recipe.lastCookedAt {
                        Section {
                            LabeledContent(.cookedTimes) {
                                Text(recipe.cookedCount, format: .number)
                            }
                            .readingAnchor(.history)
                            LabeledContent(.lastCooked) {
                                Text(lastCooked, format: .dateTime.day().month().year())
                            }
                        } header: {
                            Label(.cookingHistory, systemImage: "frying.pan")
                        }
                    }
                }
                .environment(\.readingScrollTracker, scrollTracker)
                .flashesScrollBarsOnMac()
                .onScrollGeometryChange(for: ReadingScrollGeometry.self) { geometry in
                    ReadingScrollGeometry(geometry)
                } action: { _, geometry in
                    scrollTracker.setAtTop(geometry.isAtTop)
                    if geometry.canScroll { restoreScroll(with: proxy) }
                }
            }
            .navigationTitle(recipe.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !isInWindow {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .close) { dismiss() }
                            .keyboardShortcut(.cancelAction)
                            .help(Text(.close))
                            .accessibilityIdentifier("reading.close")
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(.editRecipe, systemImage: "pencil") { isEditing = true }
                        .help(Text(.editRecipe))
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
        .windowPagePresentationSizing()
        .sheet(isPresented: $isEditing, onDismiss: closeIfDeleted) {
            // Handed on explicitly: on the Mac this nested sheet doesn't inherit them.
            RecipeDetailView(recipe: recipe)
                .environment(appModels)
        }
        .cookingModeCover(item: $recipeToCook)
        .recipeCommands(RecipeCommandTarget(
            recipe: recipe,
            open: nil,
            edit: { isEditing = true },
            cook: { recipeToCook = recipe },
            delete: nil
        ), isActive: !isEditing && recipeToCook == nil)
        .task {
            if ShowcaseData.screen == .cooking && !isInWindow { recipeToCook = recipe }
            if ShowcaseData.screen == .editor && !isInWindow { isEditing = true }
        }
        .tracksPresentation(isEnabled: !isInWindow)
    }

    /// Once the (rebuilt) list can scroll, scrolls back to the saved row and starts saving again.
    ///
    /// The scroll waits until the rebuilt list has finished its current update.
    private func restoreScroll(with proxy: ScrollViewProxy) {
        guard !scrollTracker.hasStartedRestore else { return }
        scrollTracker.hasStartedRestore = true
        Task {
            if let scrollAnchor {
                await Task.yield()
                proxy.scrollTo(scrollAnchor, anchor: .top)
            }
            scrollTracker.onTopAnchorChange = { scrollAnchor = $0 }
            scrollTracker.isReporting = true
        }
    }

    /// The editor can delete the recipe; then there is nothing left to read.
    private func closeIfDeleted() {
        if recipe.isDeleted || recipe.modelContext == nil {
            dismiss()
        }
    }
}
