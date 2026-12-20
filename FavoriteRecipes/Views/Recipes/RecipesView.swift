import SwiftUI
import SwiftData

struct RecipesView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppNavigation.self) private var navigation
    @AppStorage("inspireMeIncludesFavorites") private var inspireIncludesFavorites = false
    @AppStorage(RecipeLayout.storageKey) private var storedLayout = RecipeLayout.carousel
    @Environment(\.horizontalSizeClass) private var hSizeClass
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Query(sort: \Recipe.createdAt, order: .reverse) private var allRecipes: [Recipe]

    @State private var filter = RecipeFilter(sort: RecipesView.storedSort)
    /// Address to fill into the import sheet, e.g. from an import link.
    @State private var importAddress: String?
    @FocusState private var isSearchFocused: Bool
    @State private var currentIndex: Int = 0
    @State private var newRecipe: Recipe?
    /// A recipe opened from Spotlight, Siri or Inspire Me that isn't in the carousel.
    @State private var openedRecipe: Recipe?
    @State private var showImport = false
    @State private var showFileImport = false
    @State private var fileError: RecipeFile.ReadError?
    @State private var showFileError = false
    /// Draft from the web import, shown once the import sheet has closed.
    @State private var importedDraft: Recipe?

    /// The sort order chosen last time, so it survives relaunches.
    private static var storedSort: RecipeSort {
        RecipeSort(rawValue: UserDefaults.standard.string(forKey: "recipeSort") ?? "") ?? .newest
    }

    // MARK: - Filtered lists

    var favoriteRecipes: [Recipe] { filter.favorites(in: allRecipes) }

    var regularRecipes: [Recipe] { filter.regular(in: allRecipes) }

    /// The grid instead of the favorites strip and carousel (Mac only).
    private var isShowingGrid: Bool {
        RecipeLayout.effective(storedLayout) == .grid
    }

    // MARK: - Body

    var body: some View {
        // Filter once per body pass instead of on every access.
        let favorites = favoriteRecipes
        let regular = regularRecipes
        let countSummary = RecipeCountSummary(shown: favorites.count + regular.count, total: allRecipes.count)

        NavigationStack {
            // ── Layout root is VStack + .background, NOT ZStack ──────────────
            // Using ZStack as the root caused SwiftUI to propose the full
            // window height to all children; the carousel's maxHeight:.infinity
            // then absorbed more space than intended on iPad/Mac, pushing the
            // Inspire Me button and page dots out of the visible area.
            // .background{} keeps the dynamic image purely decorative —
            // it does not participate in layout — and the VStack receives the
            // exact safe-area–bounded content height from NavigationStack.
            // The favorites strip shows only above the carousel.
            RecipesPageLayout(showsFavorites: !favorites.isEmpty
                              && !dynamicTypeSize.isAccessibilitySize && !isShowingGrid) {
                // Category filter — fixed height ~50 pt
                CategoryFilterView(selected: $filter.category)
                    .padding(.vertical, 10)

                if favorites.isEmpty && regular.isEmpty {
                    Spacer()
                    if allRecipes.isEmpty {
                        EmptyCarouselView(onAdd: addNewRecipe)
                    } else if filter.isSearching {
                        ContentUnavailableView.search(text: filter.searchText)
                    } else if filter.hasExtraFilters {
                        ContentUnavailableView {
                            Label(.noMatchingRecipes, systemImage: "line.3.horizontal.decrease.circle")
                        } description: {
                            Text(.noMatchingRecipesMessage)
                        } actions: {
                            Button(.resetFilters) {
                                filter.minimumRating = 0
                                filter.tag = nil
                            }
                        }
                    } else {
                        // Recipes exist, just none in the selected category.
                        ContentUnavailableView {
                            Label(.noRecipesInCategory, systemImage: "line.3.horizontal.decrease.circle")
                        } description: {
                            Text(.noRecipesInCategoryMessage)
                        }
                    }
                    Spacer()
                } else {
                    ActiveTimersList()
                        .padding(.bottom, 8)

                    if dynamicTypeSize.isAccessibilitySize {
                        // Fixed-size cards cannot hold accessibility text sizes; use a list.
                        RecipeListView(
                            recipes: favorites + regular,
                            inspirationCandidates: inspirationCandidates,
                            onPick: show
                        )
                    } else if isShowingGrid {
                        // Favorites first; the grid marks them with a heart.
                        RecipeGridView(
                            recipes: favorites + regular,
                            inspirationCandidates: inspirationCandidates,
                            onPick: show
                        )
                    } else {
                        // Favorites strip — fixed ~150 pt, horizontal scroll inside
                        if !favorites.isEmpty {
                            FavoritesSection(recipes: favorites)
                                .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
                        }

                        if regular.isEmpty {
                            // Every recipe in view is a favorite, so the carousel is empty.
                            ContentUnavailableView {
                                Label(.allRecipesAreFavorites, systemImage: "heart")
                            } description: {
                                Text(.allRecipesAreFavoritesMessage)
                            }
                            .frame(maxHeight: .infinity)
                        } else {
                            RecipeCarouselSection(
                                recipes: regular,
                                inspirationCandidates: inspirationCandidates,
                                currentIndex: $currentIndex,
                                isKeyboardEnabled: !isSearchFocused,
                                onPick: show
                            )
                        }
                    }
                }
            }
            // The keyboard of a sheet (e.g. the editor) must not squeeze the carousel; it also
            // stayed squeezed after the keyboard was gone. The search field sits in the bar above.
            .ignoresSafeArea(.keyboard)
            .background {
                RecipesBackground(recipe: regular[safe: currentIndex])
                    .animation(.easeInOut(duration: 0.55), value: currentIndex)
            }
            .recipeSearchable(text: $filter.searchText)
            .searchFocused($isSearchFocused)
            .recipesScreenCommands(filter: $filter, isSearchFocused: $isSearchFocused)
            .onChange(of: filter.sort) { UserDefaults.standard.set(filter.sort.rawValue, forKey: "recipeSort") }
            .onChange(of: filter) {
                withAnimation(.carouselPaging(reduceMotion: reduceMotion)) { currentIndex = 0 }
            }
            .navigationTitle(.myRecipes)
            // The Mac title bar doesn't show subtitles; there the sidebar shows the count.
            .navigationSubtitle(countSummary.text)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    SortFilterMenu(filter: $filter, availableTags: TagList.all(in: allRecipes))
                }
                ToolbarItem(placement: .topBarLeading) {
                    CloudSyncButton()
                }
                if RecipeLayout.isGridAvailable {
                    ToolbarItem(placement: .primaryAction) {
                        RecipeLayoutPicker(layout: $storedLayout)
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    WhatCanICookButton { id in
                        openedRecipe = allRecipes.first { $0.id == id }
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button(.newRecipeMenu, systemImage: "square.and.pencil", action: addNewRecipe)
                            .accessibilityIdentifier("newRecipeButton")
                        Button(.importFromWeb, systemImage: "globe") {
                            importAddress = nil
                            showImport = true
                        }
                        .accessibilityIdentifier("importButton")
                        Button(.importFromFile, systemImage: "doc.badge.arrow.up") {
                            showFileImport = true
                        }
                        .accessibilityIdentifier("importFileButton")
                    } label: {
                        Label(.addRecipe, systemImage: "plus.circle.fill")
                            .font(.title3)
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .accessibilityIdentifier("addMenu")
                    .help(Text(.addRecipe))
                }
            }
            .fileImporter(isPresented: $showFileImport, allowedContentTypes: [.favoriteRecipe]) { result in
                if case .success(let url) = result { openRecipeFile(url) }
            }
            .alert(.recipeFileErrorTitle, isPresented: $showFileError) {
            } message: {
                Text(fileError?.message ?? .recipeFileUnreadable)
            }
            .sheet(item: $newRecipe) { recipe in
                RecipeDetailView(recipe: recipe, isNew: true)
            }
            .sheet(isPresented: $showImport, onDismiss: showImportedDraft) {
                ImportRecipeView(initialAddress: importAddress) { importedDraft = $0 }
            }
            .recipeReadingSheet(item: $openedRecipe)
            // Requests from Siri, Shortcuts and Spotlight.
            .onChange(of: navigation.pendingRecipeID) { showPendingRecipe() }
            .onChange(of: navigation.requestedAction) { performRequestedAction() }
            .onChange(of: navigation.presentedCount) {
                // Something was closed: pick up a request that was waiting for it.
                showPendingRecipe()
                performRequestedAction()
            }
            .task {
                showPendingRecipe()
                performRequestedAction()
                if ShowcaseData.opensRecipe, let featured = regularRecipes.first {
                    #if targetEnvironment(macCatalyst)
                    // After the window has its final size, which the sheet's height depends on.
                    try? await Task.sleep(for: .seconds(1))
                    #endif
                    openedRecipe = featured
                }
            }
            // Keep Spotlight in sync; waits briefly so typing doesn't reindex on every keystroke.
            .task(id: SpotlightIndexer.signature(of: allRecipes)) {
                do {
                    try await Task.sleep(for: .seconds(2))
                } catch {
                    return
                }
                await SpotlightIndexer.reindex(allRecipes)
            }
            .onChange(of: regular.count) { _, count in
                if currentIndex >= count {
                    withAnimation { currentIndex = max(0, count - 1) }
                }
            }
            .animation(.easeInOut(duration: 0.35), value: favorites.isEmpty)
        }
    }

    // MARK: - Helpers

    /// Opens an unsaved draft; RecipeDetailView inserts it only when the user taps Add.
    private func addNewRecipe() {
        newRecipe = Recipe()
    }

    /// Scrolls the carousel to the recipe, or opens it if it is already the centre card or isn't in
    /// the carousel (a favorite, or hidden by the current filter or search). Opening the centre card
    /// matters with a single recipe: Inspire Me can only pick that one, and must still respond.
    private func show(_ recipe: Recipe) {
        if dynamicTypeSize.isAccessibilitySize || isShowingGrid {
            // The list and the grid have no carousel position to scroll to.
            openedRecipe = recipe
        } else if let index = regularRecipes.firstIndex(where: { $0.id == recipe.id }), index != currentIndex {
            withAnimation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(response: 0.50, dampingFraction: 0.62)) {
                currentIndex = index
            }
        } else {
            openedRecipe = recipe
        }
    }

    /// Handles menu commands and import links.
    private func performRequestedAction() {
        // Wait until open editors have closed; they close themselves when a request arrives.
        guard navigation.canPresent else { return }
        switch navigation.consumeRequestedAction(on: .recipes) {
        case .newRecipe:
            addNewRecipe()
        case .openRecipeFile(let url):
            openRecipeFile(url)
        case .importRecipe(let address):
            importAddress = address
            showImport = true
        case .importRecipeFile:
            showFileImport = true
        case .createBackup, .restoreBackup, nil:
            break
        }
    }

    private func showPendingRecipe() {
        guard navigation.canPresent else { return }
        guard let id = navigation.consumePendingRecipe(),
              let recipe = allRecipes.first(where: { $0.id == id })
        else { return }
        show(recipe)
    }

    /// Opens the imported draft for review after the import sheet has gone away.
    private func showImportedDraft() {
        guard let draft = importedDraft else { return }
        importedDraft = nil
        newRecipe = draft
    }
}

extension RecipesView {
    /// Opens a shared recipe file as a draft to review before it is added.
    private func openRecipeFile(_ url: URL) {
        do {
            newRecipe = try RecipeFile.read(from: url).makeDraft()
        } catch let error as RecipeFile.ReadError {
            fileError = error
            showFileError = true
        } catch {
            fileError = .unreadable
            showFileError = true
        }
    }

    /// Recipes Inspire Me may pick from; favorites only if enabled in Options or if there is nothing else.
    var inspirationCandidates: [Recipe] {
        InspirationPicker.candidates(regular: regularRecipes, favorites: favoriteRecipes,
                                     includesFavorites: inspireIncludesFavorites)
    }
}
