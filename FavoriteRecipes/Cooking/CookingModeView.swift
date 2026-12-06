import SwiftUI

/// Full-screen view for cooking along: tick off ingredients, then step through the preparation.
/// On wide screens (iPad, Mac) the ingredients and the steps are shown side by side.
/// The screen stays awake while it is shown.
struct CookingModeView: View {
    let recipe: Recipe
    /// Shown in a Mac window of its own rather than full screen; the window has its own close button.
    var isInWindow = false

    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var model: CookingModel
    @State private var tab = CookingTab.ingredients
    @State private var isLogging = false

    init(recipe: Recipe, isInWindow: Bool = false) {
        self.recipe = recipe
        self.isInWindow = isInWindow
        let model = CookingModel(recipe: recipe)
        // The App Store screenshot shows the last step, the one in the oven.
        if ShowcaseData.screen == .cooking {
            model.currentStep = max(model.steps.count - 1, 0)
        }
        _model = State(initialValue: model)
        // Recipes without ingredients text go straight to the steps.
        let hasIngredients = !CookingParser.ingredients(from: recipe.ingredientsText).isEmpty
        _tab = State(initialValue: hasIngredients ? .ingredients : .steps)
    }

    var body: some View {
        NavigationStack {
            VStack {
                ActiveTimersList()
                if horizontalSizeClass == .regular {
                    HStack(alignment: .top, spacing: 0) {
                        CookingIngredientsList(model: model)
                            .containerRelativeFrame(.horizontal) { width, _ in width * 0.38 }
                        Divider()
                        CookingStepsView(model: model, onFinish: { isLogging = true })
                    }
                } else {
                    VStack {
                        Picker(.cookingMode, selection: $tab) {
                            Text(.ingredients).tag(CookingTab.ingredients)
                            Text(.instructions).tag(CookingTab.steps)
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal)
                        .accessibilityIdentifier("cookingTabs")

                        switch tab {
                        case .ingredients:
                            CookingIngredientsList(model: model)
                        case .steps:
                            CookingStepsView(model: model, onFinish: { isLogging = true })
                        }
                    }
                }
            }
            // Stepping through the steps side by side (unfolded Duo, iPad) means the steps are what
            // matters, so folding to one column shows them instead of the ingredients.
            .onChange(of: model.currentStep) { tab = .steps }
            .flashesScrollBarsOnMac()
            .navigationTitle(recipe.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.logCooking, systemImage: "checkmark.circle") { isLogging = true }
                        .help(Text(.logCooking))
                }
                if !isInWindow {
                    ToolbarItem(placement: .confirmationAction) {
                        // Closes with an X; the check mark on the left logs the cooking.
                        Button(role: .close) { dismiss() }
                            .keyboardShortcut(.cancelAction)
                            .help(Text(.close))
                            .accessibilityIdentifier("cooking.done")
                    }
                }
            }
            .sheet(isPresented: $isLogging) {
                CookLogSheet(recipe: recipe)
            }
        }
        .keepScreenAwake()
        .tracksPresentation(isEnabled: !isInWindow)
    }
}
