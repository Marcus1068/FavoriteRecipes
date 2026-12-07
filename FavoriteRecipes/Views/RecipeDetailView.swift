import SwiftUI
import SwiftData
import PhotosUI

struct RecipeDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(UndoDeleteModel.self) private var undoDelete
    @Environment(ShoppingStore.self) private var shoppingStore
    @Query private var allRecipes: [Recipe]
    @Bindable var recipe: Recipe
    /// A new recipe is a draft: it is only inserted into the model context
    /// when the user taps Add, so cancelling leaves nothing behind.
    var isNew = false

    // Photo pickers
    @State private var recipePhotoItem: PhotosPickerItem?
    @State private var ingredientsPhotoItem: PhotosPickerItem?

    // Sheet control
    @State private var showRecipeCamera      = false
    @State private var showIngredientsCamera = false
    @State private var showPDFPicker         = false

    @State private var extraction = IngredientsExtractionModel()

    // Confirmations
    @State private var recipeToDelete: Recipe?
    @State private var showDiscardConfirmation = false
    @State private var showCookLog = false

    /// The recipe as it was when editing began, so Cancel can put it back.
    @State private var original: RecipeSnapshot?
    @State private var wasDeleted = false

    /// Tags already used by other recipes, offered as suggestions.
    private var knownTags: [String] { TagList.all(in: allRecipes) }

    var body: some View {
        NavigationStack {
            Form {
                RecipePhotoSection(
                    recipe: recipe,
                    photoItem: $recipePhotoItem,
                    onTakePhoto: { showRecipeCamera = true }
                )
                RecipeNameSection(recipe: recipe)
                if RecipeAssistant.isAvailable && recipe.hasContent {
                    RecipeCleanupSection(recipe: recipe)
                }
                RecipeCategorySection(recipe: recipe)
                RecipeTagsSection(recipe: recipe, knownTags: knownTags)
                RecipeDetailsSection(recipe: recipe)
                RecipeIngredientsSection(
                    recipe: recipe,
                    extractionMessage: extraction.message,
                    extractionError: extraction.error,
                    photoItem: $ingredientsPhotoItem,
                    onTakePhoto: { showIngredientsCamera = true },
                    onChoosePDF: { showPDFPicker = true }
                )
                RecipeTextSection(
                    title: .instructions,
                    systemImage: "list.number",
                    placeholder: .instructionsPlaceholder,
                    text: $recipe.instructions
                )
                RecipeTextSection(
                    title: .notes,
                    systemImage: "note.text",
                    placeholder: .notesPlaceholder,
                    text: $recipe.notes
                )
                RecipeSourceSection(recipe: recipe)
                if !isNew {
                    CookingHistorySection(recipe: recipe) { showCookLog = true }
                }
                if !isNew {
                    Section {
                        Button(role: .destructive) {
                            recipeToDelete = recipe
                        } label: {
                            Label(.deleteRecipe, systemImage: "trash")
                        }
                        .accessibilityIdentifier("editor.delete")
                        // Attached to the button, so on iPad the popover points at it.
                        .confirmDeletion(of: $recipeToDelete) { recipe in
                            wasDeleted = true
                            undoDelete.delete(recipe, from: modelContext)
                            dismiss()
                        }
                    }
                }
            }
            .flashesScrollBarsOnMac()
            .navigationTitle(recipe.name.isEmpty ? String(localized: .newRecipe) : recipe.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel, action: cancel)
                        .keyboardShortcut(.cancelAction)
                        .accessibilityIdentifier("editor.cancel")
                        // Attached to the button, so on iPad the popover points at it.
                        .confirmationDialog(
                            Text(isNew ? .discardRecipeConfirmTitle : .discardChangesConfirmTitle),
                            isPresented: $showDiscardConfirmation,
                            titleVisibility: .visible
                        ) {
                            Button(.discard, role: .destructive, action: discard)
                            Button(.keepEditing, role: .cancel) {}
                        }
                }
                if isNew {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(role: .confirm, action: addDraft) {
                            Label(.add, systemImage: "checkmark")
                        }
                            .disabled(!recipe.hasContent)
                            .accessibilityIdentifier("editor.add")
                    }
                } else {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(role: .confirm) { dismiss() }
                            .accessibilityIdentifier("editor.done")
                    }
                }
            }
            // Swiping a draft away would silently lose what was entered.
            .interactiveDismissDisabled(isNew && recipe.hasContent)
            .tracksPresentation(isProtected: isNew && recipe.hasContent)
            .sheet(isPresented: $showCookLog) {
                CookLogSheet(recipe: recipe)
            }
            .onAppear {
                if !isNew && original == nil { original = RecipeSnapshot(recipe) }
            }
            .onDisappear(perform: updateShoppingList)
            // Camera sheets (unavailable on Mac Catalyst)
#if !targetEnvironment(macCatalyst)
            .sheet(isPresented: $showRecipeCamera) {
                CameraPickerView { data in recipe.recipeImageData = data }
            }
            .sheet(isPresented: $showIngredientsCamera) {
                CameraPickerView { data in
                    recipe.ingredientsImageData = data
                    extractText(fromImageData: data)
                }
            }
#endif
            .fileImporter(isPresented: $showPDFPicker, allowedContentTypes: [.pdf]) { result in
                guard case .success(let url) = result else { return }
                guard let data = Self.readSecurityScoped(url) else {
                    extraction.error = .couldNotReadPDF
                    return
                }
                recipe.ingredientsPDFData = data
                extractText(fromPDFData: data)
            }
            // Photo transfers
            .onChange(of: recipePhotoItem) { _, item in
                guard let item else { return }
                Task {
                    guard let image = await loadImage(from: item) else {
                        extraction.error = .couldNotLoadPhoto
                        return
                    }
                    recipe.recipeImageData = image.jpegDataFitting()
                }
            }
            .onChange(of: ingredientsPhotoItem) { _, item in
                guard let item else { return }
                Task {
                    guard let image = await loadImage(from: item) else {
                        extraction.error = .couldNotLoadPhoto
                        return
                    }
                    guard let data = image.jpegDataFitting() else {
                        extraction.error = .couldNotLoadPhoto
                        return
                    }
                    recipe.ingredientsImageData = data
                    extractText(fromImageData: data)
                }
            }
        }
        // Room for a whole recipe on iPad and the Mac; on iPhone it stays a full-height sheet.
        .windowPagePresentationSizing()
    }

    // MARK: - Adding

    private func addDraft() {
        modelContext.insert(recipe)
        dismiss()
    }

    // MARK: - Cancelling

    /// Closes the editor, asking first when that would lose something.
    private func cancel() {
        let hasChanges = if isNew {
            recipe.hasContent
        } else {
            original.map { !$0.hasSameEditableContent(as: recipe) } ?? false
        }
        if hasChanges {
            showDiscardConfirmation = true
        } else {
            dismiss()
        }
    }

    /// Drops a draft, or puts an existing recipe back the way it was.
    private func discard() {
        if !isNew { original?.restore(into: recipe) }
        dismiss()
    }

    /// Keeps the recipe's entry on the shopping list in step with a new name, ingredients or servings.
    private func updateShoppingList() {
        guard !isNew, !wasDeleted, let original else { return }
        let ingredientsChanged = recipe.ingredientsText != original.ingredientsText
            || recipe.servings != original.servings
        guard ingredientsChanged || recipe.name != original.name else { return }
        shoppingStore.update(from: recipe, previousServings: original.servings,
                             ingredientsChanged: ingredientsChanged)
    }

    // MARK: - File import

    /// Loads the picked photo; nil when the transfer fails or the data isn't an image.
    private func loadImage(from item: PhotosPickerItem) async -> UIImage? {
        guard let raw = try? await item.loadTransferable(type: Data.self) else { return nil }
        return UIImage(data: raw)
    }

    /// Reads a file picked with `fileImporter`, which is outside the sandbox.
    private static func readSecurityScoped(_ url: URL) -> Data? {
        let didAccess = url.startAccessingSecurityScopedResource()
        defer { if didAccess { url.stopAccessingSecurityScopedResource() } }
        return try? Data(contentsOf: url)
    }

    // MARK: - Text extraction

    private func extractText(fromImageData data: Data) {
        Task { await extraction.extract(fromImageData: data, into: recipe, isNew: isNew) }
    }

    private func extractText(fromPDFData data: Data) {
        Task { await extraction.extract(fromPDFData: data, into: recipe, isNew: isNew) }
    }
}
