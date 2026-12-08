import SwiftUI
import SwiftData

struct OptionsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppNavigation.self) private var navigation
    @Environment(UndoDeleteModel.self) private var undoDelete
    @Environment(BackupModel.self) private var backup
    @Query private var recipes: [Recipe]

    @State private var showConfirmGenerate = false
    @State private var showConfirmDelete   = false
    @State private var generationDone      = false
    @AppStorage("inspireMeIncludesFavorites") private var inspireIncludesFavorites = false
    @AppStorage(CookingAnimationSettings.key) private var cookingAnimations = CookingAnimationSettings.defaultValue
    @AppStorage(CookingSpeechSettings.key) private var readsStepsAloud = CookingSpeechSettings.defaultValue

    var body: some View {
        let categoryCounts = recipes.reduce(into: [RecipeCategory: Int]()) { $0[$1.category, default: 0] += 1 }

        NavigationStack {
            List {
                // MARK: Inspire Me
                Section {
                    Toggle(isOn: $inspireIncludesFavorites) {
                        Label(.inspireMeIncludesFavorites, systemImage: "heart")
                    }
                } header: {
                    Label(.inspireMe, systemImage: "sparkles")
                } footer: {
                    Text(.inspireMeFooter)
                }

                // MARK: Cooking Mode
                Section {
                    Toggle(isOn: $cookingAnimations) {
                        Label(.cookingAnimationsToggle, systemImage: "play.circle")
                    }
                } header: {
                    Label(.cookingMode, systemImage: "frying.pan")
                } footer: {
                    Text(.cookingAnimationsFooter)
                }

                Section {
                    Toggle(isOn: $readsStepsAloud) {
                        Label(.readStepsAutomatically, systemImage: "speaker.wave.2")
                    }
                    NavigationLink(value: OptionsDestination.speechVoices) {
                        Label(.speechVoiceSettings, systemImage: "person.wave.2")
                    }
                    .accessibilityIdentifier("options.speechVoices")
                } footer: {
                    Text(.readStepsAutomaticallyFooter)
                }

                // MARK: Introduction
                Section {
                    Button(.showOnboarding, systemImage: "questionmark.circle") {
                        navigation.isShowingOnboarding = true
                    }
                }

                // MARK: Sample Data (developer tool: needs sample images in the asset catalog)
                #if DEBUG
                Section {
                    Button {
                        showConfirmGenerate = true
                    } label: {
                        Label(.generateSampleRecipes, systemImage: "wand.and.stars")
                    }
                    .confirmationDialog(
                        Text(.generateSampleRecipesConfirmTitle),
                        isPresented: $showConfirmGenerate,
                        titleVisibility: .visible
                    ) {
                        Button(.generate) {
                            SampleDataGenerator.generate(in: modelContext)
                            generationDone = true
                        }
                        Button(.cancel, role: .cancel) {}
                    } message: {
                        Text(.generateSampleRecipesConfirmMessage)
                    }
                } header: {
                    Label(.sampleData, systemImage: "doc.badge.plus")
                } footer: {
                    Text(.sampleDataFooter)
                }
                #endif

                // MARK: Backup
                BackupSection(model: backup)

                // MARK: Data
                Section {
                    Button(role: .destructive) {
                        showConfirmDelete = true
                    } label: {
                        Label(.deleteAllRecipes, systemImage: "trash")
                    }
                    .confirmationDialog(
                        Text(.deleteAllRecipesConfirmTitle),
                        isPresented: $showConfirmDelete,
                        titleVisibility: .visible
                    ) {
                        Button(.deleteAll, role: .destructive) {
                            undoDelete.delete(recipes, from: modelContext)
                        }
                        Button(.cancel, role: .cancel) {}
                    } message: {
                        Text(.deleteAllRecipesConfirmMessage(recipes.count))
                    }
                    .disabled(recipes.isEmpty)
                } header: {
                    Label(.data, systemImage: "externaldrive")
                }

                // MARK: Stats
                Section {
                    LabeledContent(.totalRecipes, value: recipes.count, format: .number)
                    LabeledContent(.favorites, value: recipes.count(where: \.isFavorite), format: .number)
                    ForEach(RecipeCategory.allCases) { cat in
                        let count = categoryCounts[cat, default: 0]
                        LabeledContent(cat.localizedName) {
                            // Only categories that have recipes get their colour, so empty ones recede.
                            Text(count, format: .number)
                                .foregroundStyle(count > 0 ? AnyShapeStyle(cat.color) : AnyShapeStyle(.secondary))
                        }
                    }
                } header: {
                    Label(.statistics, systemImage: "chart.bar")
                }
            }
            #if targetEnvironment(macCatalyst)
            .navigationTitle(.settingsTitle)
            #else
            .navigationTitle(.options)
            #endif
            .navigationDestination(for: OptionsDestination.self) { destination in
                switch destination {
                case .speechVoices:
                    SpeechVoiceSettingsView()
                }
            }
            .alert(.sampleRecipesGeneratedTitle, isPresented: $generationDone) {
                Button(.ok, role: .cancel) {}
            } message: {
                Text(.sampleRecipesGeneratedMessage)
            }
        }
    }
}

#Preview {
    OptionsView()
        .environment(AppNavigation())
        .environment(UndoDeleteModel())
        .environment(ShoppingStore())
        .environment(BackupModel())
        .modelContainer(for: Recipe.self, inMemory: true)
}
