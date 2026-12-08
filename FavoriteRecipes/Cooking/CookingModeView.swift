import SwiftUI

/// Full-screen view for cooking along: tick off ingredients, then step through the preparation.
/// On wide screens (iPad, Mac) the ingredients and the steps are shown side by side.
/// The screen stays awake while it is shown.
struct CookingModeView: View {
    let recipe: Recipe
    /// Shown in a Mac window of its own rather than full screen; the window has its own close button.
    var isInWindow = false

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dismissWindow) private var dismissWindow
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var model: CookingModel
    @State private var speech: CookingSpeech
    @AppStorage(CookingSpeechSettings.key) private var readsStepsAloud = CookingSpeechSettings.defaultValue
    @State private var tab = CookingTab.ingredients
    @State private var isLogging = false
    /// "Done Cooking" was tapped: in a Mac window, saving the log entry also closes the window.
    @State private var isFinishing = false
    @State private var didLog = false

    init(recipe: Recipe, isInWindow: Bool = false) {
        self.recipe = recipe
        self.isInWindow = isInWindow
        let model = CookingModel(recipe: recipe)
        // The App Store screenshot shows the last step, the one in the oven.
        if ShowcaseData.screen == .cooking {
            model.currentStep = max(model.steps.count - 1, 0)
        }
        _model = State(initialValue: model)
        _speech = State(initialValue: CookingSpeech(steps: model.steps))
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
                        CookingStepsView(model: model, speech: speech, onFinish: finish, onClose: windowCloseAction)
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
                            CookingStepsView(model: model, speech: speech, onFinish: finish, onClose: windowCloseAction)
                        }
                    }
                }
            }
            // Stepping through the steps side by side (unfolded Duo, iPad) means the steps are what
            // matters, so folding to one column shows them instead of the ingredients.
            .onChange(of: model.currentStep) { _, step in
                tab = .steps
                guard model.steps.indices.contains(step) else { return }
                speech.stepChanged(to: model.steps[step], readsAutomatically: readsStepsAloud)
            }
            .flashesScrollBarsOnMac()
            .navigationTitle(recipe.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.logCooking, systemImage: "checkmark.circle", action: logCooking)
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
            .sheet(isPresented: $isLogging, onDismiss: closeIfFinished) {
                CookLogSheet(recipe: recipe, onSave: { didLog = true })
            }
        }
        .onDisappear { speech.stop() }
        .keepScreenAwake()
        .tracksPresentation(isEnabled: !isInWindow)
    }

    /// Closes the Mac cooking window; `nil` when cooking mode is full screen and has its own X.
    private var windowCloseAction: (() -> Void)? {
        guard isInWindow else { return nil }
        return { closeWindow() }
    }

    /// Logs the cooking from the toolbar; the window stays open to keep cooking.
    private func logCooking() {
        isFinishing = false
        didLog = false
        isLogging = true
    }

    /// "Done Cooking" on the last step logs the cooking and, once saved, closes the Mac window.
    private func finish() {
        isFinishing = true
        didLog = false
        isLogging = true
    }

    /// Cancelling the log entry keeps the window open, so cooking can go on.
    private func closeIfFinished() {
        if isInWindow, isFinishing, didLog {
            closeWindow()
        }
    }

    private func closeWindow() {
        dismissWindow(value: MacWindow.cooking(recipe.id))
    }
}
